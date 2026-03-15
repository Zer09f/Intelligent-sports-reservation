package com.gymsys.framework.web.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import com.gymsys.common.constant.CacheConstants;
import com.gymsys.common.constant.Constants;
import com.gymsys.common.constant.UserConstants;
import com.gymsys.common.constant.redis.RedisConstants;
import com.gymsys.common.core.domain.entity.SysUser;
import com.gymsys.common.core.domain.model.RegisterBody;
import com.gymsys.common.core.redis.RedisCache;
import com.gymsys.common.exception.user.CaptchaException;
import com.gymsys.common.exception.user.CaptchaExpireException;
import com.gymsys.common.utils.DateUtils;
import com.gymsys.common.utils.MessageUtils;
import com.gymsys.common.utils.PasswordUtils;
import com.gymsys.common.utils.SecurityUtils;
import com.gymsys.common.utils.StringUtils;
import com.gymsys.framework.manager.AsyncManager;
import com.gymsys.framework.manager.factory.AsyncFactory;
import com.gymsys.system.domain.SysUserRole;
import com.gymsys.system.mapper.SysUserRoleMapper;
import com.gymsys.system.service.ISysConfigService;
import com.gymsys.system.service.ISysUserService;

/**
 * 注册校验方法
 * 
 * @author ruoyi
 */
@Component
public class SysRegisterService {
    @Autowired
    private ISysUserService userService;

    @Autowired
    private ISysConfigService configService;

    @Autowired
    private RedisCache redisCache;

    @Autowired
    private SysUserRoleMapper userRoleMapper;

    /** 普通用户角色ID（对应 sys_role 中 role_key='user' 的那条记录） */
    private static final Long NORMAL_USER_ROLE_ID = 100L;

    /**
     * 注册
     */
    public String register(RegisterBody registerBody) {
        String msg = "", username = registerBody.getUsername(), password = registerBody.getPassword();
        String email = registerBody.getEmail();
        String emailCode = registerBody.getEmailCode();
        String code = registerBody.getCode();
        String uuid = registerBody.getUuid();
        Boolean agreeToTerms = registerBody.getAgreeToTerms();

        SysUser sysUser = new SysUser();
        sysUser.setUserName(username);

        // 1. 验证图形验证码
        if (StringUtils.isNotEmpty(code) && StringUtils.isNotEmpty(uuid)) {
            try {
                validateCaptcha(username, code, uuid);
            } catch (CaptchaExpireException e) {
                msg = "图形验证码已过期，请刷新后重试";
                return msg;
            } catch (CaptchaException e) {
                msg = "图形验证码错误";
                return msg;
            }
        }

        // 2. 验证用户协议同意
        if (agreeToTerms == null || !agreeToTerms) {
            msg = "请先同意用户协议";
        }
        // 3. 验证用户名
        else if (StringUtils.isEmpty(username)) {
            msg = "用户名不能为空";
        } else if (username.length() < UserConstants.USERNAME_MIN_LENGTH
                || username.length() > UserConstants.USERNAME_MAX_LENGTH) {
            msg = "账户长度必须在2到20个字符之间";
        }
        // 4. 验证邮箱
        else if (StringUtils.isEmpty(email)) {
            msg = "邮箱不能为空";
        } else if (!isValidEmail(email)) {
            msg = "邮箱格式不正确";
        }
        // 5. 验证密码
        else if (StringUtils.isEmpty(password)) {
            msg = "用户密码不能为空";
        } else if (password.length() < UserConstants.PASSWORD_MIN_LENGTH
                || password.length() > UserConstants.PASSWORD_MAX_LENGTH) {
            msg = "密码长度必须在5到20个字符之间";
        }
        // 6. 验证密码强度（至少中等强度）
        else if (!PasswordUtils.meetsMinimumRequirement(password)) {
            PasswordUtils.PasswordStrength strength = PasswordUtils.checkStrength(password);
            msg = "密码强度不足，" + strength.getDescription() + "，请使用更复杂的密码";
        }
        // 7. 验证邮箱验证码
        else if (StringUtils.isEmpty(emailCode)) {
            msg = "邮箱验证码不能为空";
        }
        // 8. 验证用户名唯一性
        else if (!userService.checkUserNameUnique(sysUser)) {
            msg = "保存用户'" + username + "'失败，注册账号已存在";
        }
        // 9. 验证邮箱验证码
        else if (!validateEmailCode(email, emailCode)) {
            msg = "邮箱验证码不正确或已过期";
        }
        // 10. 创建用户
        else {
            sysUser.setNickName(username);
            sysUser.setEmail(email);
            sysUser.setPwdUpdateDate(DateUtils.getNowDate());
            // 密码加密存储（BCrypt算法）
            sysUser.setPassword(SecurityUtils.encryptPassword(password));
            boolean regFlag = userService.registerUser(sysUser);
            if (!regFlag) {
                msg = "注册失败,请联系系统管理人员";
            } else {
                // 自动绑定「普通用户」角色
                try {
                    SysUserRole userRole = new SysUserRole();
                    userRole.setUserId(sysUser.getUserId());
                    userRole.setRoleId(NORMAL_USER_ROLE_ID);
                    userRoleMapper.batchUserRole(java.util.Collections.singletonList(userRole));
                } catch (Exception e) {
                    // 角色绑定失败不影响注册成功
                    AsyncManager.me().execute(
                            AsyncFactory.recordLogininfor(username, Constants.REGISTER, "角色绑定失败: " + e.getMessage()));
                }
                AsyncManager.me().execute(AsyncFactory.recordLogininfor(username, Constants.REGISTER,
                        MessageUtils.message("user.register.success")));
            }
        }
        return msg;
    }

    /**
     * 验证邮箱格式
     * 
     * @param email 邮箱
     * @return 是否有效
     */
    private boolean isValidEmail(String email) {
        String emailRegex = "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$";
        return email.matches(emailRegex);
    }

    /**
     * 验证邮箱验证码
     * 
     * @param email 邮箱
     * @param code  验证码
     * @return 是否正确
     */
    private boolean validateEmailCode(String email, String code) {
        // 按邮箱地址获取对应的验证码
        String codeKey = RedisConstants.MAIL_CODE + email;
        String cachedCode = redisCache.getCacheObject(codeKey);
        if (cachedCode == null) {
            return false;
        }
        // 验证成功后删除验证码
        redisCache.deleteObject(codeKey);
        return code.equalsIgnoreCase(cachedCode);
    }

    /**
     * 校验验证码
     * 
     * @param username 用户名
     * @param code     验证码
     * @param uuid     唯一标识
     * @return 结果
     */
    public void validateCaptcha(String username, String code, String uuid) {
        String verifyKey = CacheConstants.CAPTCHA_CODE_KEY + StringUtils.nvl(uuid, "");
        String captcha = redisCache.getCacheObject(verifyKey);
        redisCache.deleteObject(verifyKey);
        if (captcha == null) {
            throw new CaptchaExpireException();
        }
        if (!code.equalsIgnoreCase(captcha)) {
            throw new CaptchaException();
        }
    }
}
