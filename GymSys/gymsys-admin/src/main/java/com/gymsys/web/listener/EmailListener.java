package com.gymsys.web.listener;

import com.gymsys.common.constant.mq.RabbitConstants;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

import java.util.Map;

/**
 * 邮件监听
 */
@Component
@Slf4j
public class EmailListener {
    @Autowired
    private JavaMailSender mailSender;

    @RabbitListener(queues = RabbitConstants.QUEUE_MAIL)
    public void sendMail(Map<String, Object> emailData, com.rabbitmq.client.Channel channel,
            org.springframework.amqp.core.Message message) {
        log.info("接收到邮件发送任务：{}", emailData);
        long deliveryTag = message.getMessageProperties().getDeliveryTag();
        try {
            String from = (String) emailData.get("from");
            String to = (String) emailData.get("to");
            String subject = (String) emailData.get("subject");
            String text = (String) emailData.get("text");

            SimpleMailMessage simpleMailMessage = new SimpleMailMessage();
            simpleMailMessage.setFrom(from);
            simpleMailMessage.setTo(to);
            simpleMailMessage.setSubject(subject);
            simpleMailMessage.setText(text);

            mailSender.send(simpleMailMessage);
            log.info("邮件发送成功");

            // 手动签收
            channel.basicAck(deliveryTag, false);
        } catch (Exception e) {
            log.error("邮件发送失败", e);
            try {
                // 发生异常拒绝签收，requeue=false 不重新入队，避免死循环
                channel.basicReject(deliveryTag, false);
            } catch (Exception ex) {
                log.error("Reject message failed", ex);
            }
        }
    }
}
