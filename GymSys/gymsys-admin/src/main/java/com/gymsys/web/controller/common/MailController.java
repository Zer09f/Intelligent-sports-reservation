package com.gymsys.web.controller.common;

import cn.hutool.core.util.RandomUtil;
import com.gymsys.common.constant.mq.RabbitConstants;
import com.gymsys.common.constant.redis.RedisConstants;
import com.gymsys.common.core.redis.RedisCache;
import com.gymsys.common.enums.code.BusinessCode;
import com.gymsys.common.enums.code.ResultCode;
import com.gymsys.common.exception.ServiceException;
import com.gymsys.framework.exception.MyAssert;
import com.gymsys.system.service.ISysUserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

@Slf4j
@RestController
@RequestMapping("/mail")
@Tag(name = "邮件发送接口")
public class MailController {
    private RabbitTemplate rabbitTemplate;
    private RedisCache redisCache;

    public MailController(
            RabbitTemplate rabbitTemplate,
            RedisCache redisCache) {
        this.rabbitTemplate = rabbitTemplate;
        this.redisCache = redisCache;
    }

    @Autowired
    private ISysUserService sysUserService;
    @Value("${spring.mail.username}")
    private String sender;

    @Operation(summary = "发送验证码邮件")
    @PostMapping("/send/{email}")
    public void send(@PathVariable(value = "email") String email) {
        // 校验邮箱是否唯一
        boolean isUnique = sysUserService.checkEmailUnique(email);
        MyAssert.error(!isUnique, BusinessCode.EMAIL_EXIST);

        // 检查发送频率限制（60秒内只能发送一次）
        String sendTimeKey = RedisConstants.MAIL_SEND_TIME + email;
        Long sendTime = redisCache.getCacheObject(sendTimeKey);
        if (sendTime != null) {
            long currentTime = System.currentTimeMillis();
            long elapsedTime = (currentTime - sendTime) / 1000;
            if (elapsedTime < 60) {
                throw new ServiceException("验证码发送过于频繁，请" + (60 - elapsedTime) + "秒后再试");
            }
        }

        //2.生成6位随机数
        String text = RandomUtil.randomNumbers(6);
        String context = "注册的验证码是：" + text + ", 该验证码5分钟之内有效！";

        Map<String, Object> emailData = new HashMap<>();
        emailData.put("from", sender);
        emailData.put("to", email);
        emailData.put("subject", "体育管理系统验证码");
        emailData.put("text", context);

        //3.使用mq发送邮件
        rabbitTemplate.convertAndSend(RabbitConstants.QUEUE_MAIL, emailData);
        
        //4.将验证码保存到redis中，按邮箱分别存储
        String codeKey = RedisConstants.MAIL_CODE + email;
        redisCache.setCacheObject(codeKey, text, 5, TimeUnit.MINUTES);
        
        //5.记录发送时间，60秒过期
        redisCache.setCacheObject(sendTimeKey, System.currentTimeMillis(), 60, TimeUnit.SECONDS);
        
        log.info("发送验证码到邮箱：{}，验证码：{}", email, text);
    }
}
