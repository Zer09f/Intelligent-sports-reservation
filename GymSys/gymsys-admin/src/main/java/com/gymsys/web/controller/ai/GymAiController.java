package com.gymsys.web.controller.ai;

import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.system.domain.dto.GymChatDto;
import com.gymsys.system.domain.dto.GymChatMessageDto;
import com.gymsys.web.ai.GymAiAssistant;
import com.gymsys.web.ai.GymAiVisionService;
import com.gymsys.web.ai.MysqlChatMemoryStoreUtil;
import dev.langchain4j.data.message.AiMessage;
import dev.langchain4j.data.message.ChatMessage;
import dev.langchain4j.data.message.ChatMessageType;
import dev.langchain4j.data.message.TextContent;
import dev.langchain4j.data.message.UserMessage;
import lombok.extern.slf4j.Slf4j;
import dev.langchain4j.community.model.dashscope.QwenStreamingChatModel;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.codec.ServerSentEvent;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Flux;

import java.lang.reflect.Method;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/ai/chat")
@Slf4j
public class GymAiController {

    @Autowired
    private GymAiAssistant gymAiAssistant;

    @Autowired
    private GymAiVisionService gymAiVisionService;

    @Autowired
    private MysqlChatMemoryStoreUtil memoryStoreUtil;

    @Autowired
    @Qualifier("qwenStreamingChatModel")
    private QwenStreamingChatModel qwenStreamingChatModel;

    @PostConstruct
    public void checkBeans() {
        if (qwenStreamingChatModel != null) {
            log.warn("✅ GymAiController: qwenStreamingChatModel 已成功注入！");
        } else {
            log.error("❌ GymAiController: qwenStreamingChatModel 注入失败！");
        }
    }

    @PostMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public ResponseEntity<Flux<ServerSentEvent<String>>> streamChat(
            @RequestBody GymChatDto chatForm) {
        Long memoryIdLong = chatForm.getMemoryId();
        if (memoryIdLong == null) {
            memoryIdLong = 1L;
        }
        final Long memoryId = memoryIdLong;
        final String originUserMsg = chatForm.getMessage();

        // 1. 获取历史对话并注入上下文
        List<ChatMessage> history = memoryStoreUtil.getMessages(memoryId);
        StringBuilder contextBuilder = new StringBuilder();
        if (!history.isEmpty()) {
            contextBuilder.append("已知之前的对话历史：\n");
            int start = Math.max(0, history.size() - 6);
            for (int i = start; i < history.size(); i++) {
                ChatMessage m = history.get(i);
                String role = (m.type() == ChatMessageType.AI) ? "助理" : "用户";
                String text = m instanceof UserMessage
                        ? ((UserMessage) m).contents().get(0).toString()
                        : ((AiMessage) m).text();
                contextBuilder.append(role).append(": ").append(text).append("\n");
            }
            contextBuilder.append("\n当前用户提问：");
        }

        try {
            com.gymsys.common.core.domain.model.LoginUser loginUser = com.gymsys.common.utils.SecurityUtils.getLoginUser();
            if (loginUser != null && loginUser.getUser() != null) {
                String phone = loginUser.getUser().getPhonenumber();
                if (phone != null && !phone.isEmpty()) {
                    contextBuilder.append("\n[系统提示：当前登录用户的默认手机号为 ").append(phone).append("。]\n");
                }
            }
        } catch (Exception e) {}

        String fullInput = contextBuilder.toString() + originUserMsg;
        StringBuilder aiResponseBuilder = new StringBuilder();

        Flux<ServerSentEvent<String>> stream = gymAiAssistant.streamChat(memoryId, fullInput)
                .doOnNext(aiResponseBuilder::append)
                .map(content -> ServerSentEvent.<String>builder().data(content).build())
                .doOnComplete(() -> {
                    String fullAiResponse = aiResponseBuilder.toString();
                    if (!fullAiResponse.isEmpty()) {
                        reactor.core.publisher.Mono.fromRunnable(() -> {
                            try {
                                List<ChatMessage> currentMessages = memoryStoreUtil.getMessages(memoryId);
                                currentMessages.add(UserMessage.from(originUserMsg));
                                currentMessages.add(AiMessage.from(fullAiResponse));
                                memoryStoreUtil.updateMessages(memoryId, currentMessages);
                                log.info("AI对话已异步保存至数据库, memoryId: {}", memoryId);
                            } catch (Exception e) {
                                log.error("异步保存聊天记录失败: {}", e.getMessage());
                            }
                        }).subscribeOn(reactor.core.scheduler.Schedulers.boundedElastic()).subscribe();
                    }
                })
                .doOnError(e -> log.error("🚨 AI调用出现报错: ", e))
                .onErrorResume(e -> Flux.just(ServerSentEvent.<String>builder().data("\n[服务端解析异常: " + e.getMessage() + "]").build()));

        return ResponseEntity.ok()
                .header("X-Accel-Buffering", "no")
                .body(stream);
    }

    @GetMapping("/history")
    public AjaxResult getChatHistory(Long memoryId) {
        if (memoryId == null) {
            memoryId = 1L;
        }
        try {
            List<ChatMessage> history = memoryStoreUtil.getMessages(memoryId);

            List<GymChatMessageDto> historyDto = history.stream()
                    .filter(message -> !isSystemOrToolMessage(message))
                    .map(this::convertToChatMessageDto)
                    .collect(Collectors.toList());

            return AjaxResult.success(historyDto);
        } catch (Exception e) {
            log.error("获取聊天历史失败", e);
            return AjaxResult.error("获取聊天历史失败");
        }
    }

    private boolean isSystemOrToolMessage(ChatMessage message) {
        return message.type() == ChatMessageType.SYSTEM ||
                message.type() == ChatMessageType.TOOL_EXECUTION_RESULT;
    }

    private GymChatMessageDto convertToChatMessageDto(ChatMessage message) {
        String content = extractContentFromMessage(message);
        return new GymChatMessageDto(message.type().name(), content, LocalDateTime.now());
    }

    /**
     * 多模态视觉大模型专用接口
     * 
     * @param request 包含 imageUrl 和 prompt 字段
     */
    @PostMapping(value = "/vision")
    public AjaxResult analyzeImage(@RequestBody java.util.Map<String, String> request) {
        String imageUrl = request.get("imageUrl");
        String prompt = request.get("prompt");

        if (org.apache.commons.lang3.StringUtils.isBlank(imageUrl)) {
            return AjaxResult.error("图片链接不能为空");
        }
        if (org.apache.commons.lang3.StringUtils.isBlank(prompt)) {
            prompt = "请详细描述这张图片的内容。";
        }

        String analyzeResult = gymAiVisionService.analyzeImage(imageUrl, prompt);
        return AjaxResult.success("解析成功", analyzeResult);
    }

    private String extractContentFromMessage(ChatMessage message) {
        try {
            Method textMethod = message.getClass().getMethod("text");
            if (textMethod != null && String.class.equals(textMethod.getReturnType())) {
                return (String) textMethod.invoke(message);
            }
        } catch (NoSuchMethodException e) {
        } catch (Exception e) {
            log.warn("调用 text() 方法失败: {}", e.getMessage());
        }

        try {
            Method contentsMethod = message.getClass().getMethod("contents");
            Object contents = contentsMethod.invoke(message);
            if (contents instanceof List) {
                List<?> contentList = (List<?>) contents;
                StringBuilder sb = new StringBuilder();
                for (Object content : contentList) {
                    if (content instanceof TextContent) {
                        sb.append(((TextContent) content).text());
                    } else {
                        sb.append(content.toString());
                    }
                }
                return sb.toString();
            }
        } catch (Exception e) {
        }

        return message.toString();
    }
}
