package com.gymsys.framework.config.mq;

import com.gymsys.common.constant.mq.RabbitConstants;
import org.springframework.amqp.core.Queue;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMailConfig {
    @Bean
    public Queue emailQueue() {
        return new Queue(RabbitConstants.QUEUE_MAIL);
    }

    //配置消息格式
    @Bean
    public MessageConverter messageConverter(){
        return new Jackson2JsonMessageConverter();
    }

}
