package com.gymsys.web.ai;

import com.alibaba.dashscope.aigc.multimodalconversation.MultiModalConversation;
import com.alibaba.dashscope.aigc.multimodalconversation.MultiModalConversationParam;
import com.alibaba.dashscope.aigc.multimodalconversation.MultiModalConversationResult;
import com.alibaba.dashscope.common.MultiModalMessage;
import com.alibaba.dashscope.common.Role;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

@Service
@Slf4j
public class GymAiVisionService {

    @Value("${langchain4j.community.dashscope.chat-model.api-key}")
    private String apiKey;

    private String getEffectiveApiKey() {
        if (com.gymsys.common.utils.StringUtils.isNotEmpty(apiKey) && !apiKey.contains("${")) {
            return apiKey;
        }
        String k1 = System.getenv("DASHSCOPE_API_KEY");
        if (com.gymsys.common.utils.StringUtils.isNotEmpty(k1))
            return k1;
        return System.getenv("Qianwen");
    }

    /**
     * 多模态视觉分析提问
     * 
     * @param imageUrl   图片的公网URL
     * @param textPrompt 用户的文字提问
     * @return 模型的文字回答
     */
    public String analyzeImage(String imageUrl, String textPrompt) {
        log.info("AI 视觉分析开始，图片URL: {}, 提示词: {}", imageUrl, textPrompt);
        try {
            MultiModalConversation conv = new MultiModalConversation();

            // 1. 构造多模态消息的内容 (包含图片和文本)
            Map<String, Object> imageContent = new HashMap<>();
            imageContent.put("image", imageUrl);

            Map<String, Object> textContent = new HashMap<>();
            textContent.put("text", textPrompt);

            // 2. 构造 User 角色消息
            MultiModalMessage userMessage = MultiModalMessage.builder()
                    .role(Role.USER.getValue())
                    .content(Arrays.asList(imageContent, textContent))
                    .build();

            // 3. 构建请求参数配置 (使用专用的视觉模型如 qwen-vl-plus)
            MultiModalConversationParam param = MultiModalConversationParam.builder()
                    .apiKey(getEffectiveApiKey())
                    .model("qwen-vl-plus")
                    .messages(java.util.Collections.singletonList(userMessage))
                    .build();

            // 4. 发起同步调用
            MultiModalConversationResult result = conv.call(param);

            // 5. 解析返回结果
            Object responseContent = result.getOutput().getChoices().get(0).getMessage().getContent();
            String reply = null;

            // 结果通常是一个包含 map 的列表，其中包含了返回的纯文本 text
            if (responseContent instanceof java.util.List) {
                java.util.List<?> contentList = (java.util.List<?>) responseContent;
                if (!contentList.isEmpty() && contentList.get(0) instanceof java.util.Map) {
                    java.util.Map<?, ?> map = (java.util.Map<?, ?>) contentList.get(0);
                    Object textObj = map.get("text");
                    if (textObj != null) {
                        reply = textObj.toString();
                    }
                }
            }

            if (reply == null) {
                reply = responseContent.toString();
            }

            log.info("AI 视觉分析完成");
            return reply;

        } catch (Exception e) {
            log.error("🚨 调用多模态视觉模型(qwen-vl-plus)失败: {}", e.getMessage(), e);
            return "图片分析失败，服务或网络异常，请直接使用文字描述。(" + e.getMessage() + ")";
        }
    }
}
