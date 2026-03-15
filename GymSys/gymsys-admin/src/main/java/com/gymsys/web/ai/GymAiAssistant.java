package com.gymsys.web.ai;

import dev.langchain4j.community.model.dashscope.QwenStreamingChatModel;
import dev.langchain4j.service.SystemMessage;
import dev.langchain4j.service.UserMessage;
import dev.langchain4j.service.V;
import dev.langchain4j.service.spring.AiService;
import dev.langchain4j.service.spring.AiServiceWiringMode;
import reactor.core.publisher.Flux;

@AiService(wiringMode = AiServiceWiringMode.EXPLICIT,
        streamingChatModel = "qwenStreamingChatModel",
        tools = {
        "gymAiTools" })
public interface GymAiAssistant {

    @SystemMessage(fromResource = "gym_ai_prompt.txt")
    Flux<String> streamChat(@V("userId") Long userId, @UserMessage String userMessage);

}
