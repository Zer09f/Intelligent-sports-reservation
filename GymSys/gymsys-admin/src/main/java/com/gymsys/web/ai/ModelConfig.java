package com.gymsys.web.ai;

import dev.langchain4j.community.model.dashscope.QwenStreamingChatModel;
import dev.langchain4j.model.chat.ChatModel;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import jakarta.annotation.PostConstruct;
import org.springframework.context.annotation.Primary;

@Configuration
@Slf4j
public class ModelConfig {
    @Value("${langchain4j.community.dashscope.chat-model.api-key}")
    public String apiKey;

    @Value("${langchain4j.community.dashscope.streaming-chat-model.model-name}")
    public String model;

    @Bean
    @Primary
    public QwenStreamingChatModel qwenStreamingChatModel(){
        return QwenStreamingChatModel.builder()
                .apiKey(apiKey)
                .modelName(model)
                .build();
    }
}
