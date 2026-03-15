package com.gymsys.web.controller.system;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import com.gymsys.common.constant.CacheConstants;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.domain.model.LoginUser;
import com.gymsys.common.core.domain.model.RefreshTokenRequest;
import com.gymsys.common.core.redis.RedisCache;
import com.gymsys.common.utils.StringUtils;
import com.gymsys.framework.web.service.TokenService;

/**
 * Token刷新接口
 */
@RestController
public class TokenRefreshController {
    @Autowired
    private TokenService tokenService;

    @Autowired
    private RedisCache redisCache;

    @PostMapping("/refresh")
    public AjaxResult refresh(@RequestBody RefreshTokenRequest request) {
        String refreshToken = request.getRefreshToken();
        if (StringUtils.isEmpty(refreshToken)) {
            return AjaxResult.error("刷新令牌不能为空");
        }

        // 拼接Redis Key
        String userKey = CacheConstants.LOGIN_TOKEN_KEY + refreshToken;
        LoginUser loginUser = redisCache.getCacheObject(userKey);

        if (StringUtils.isNull(loginUser)) {
            return AjaxResult.error("登录已过期，请重新登录");
        }

        // 刷新令牌机制：删除旧令牌，生成新令牌 (Token Rotation)
        redisCache.deleteObject(userKey);

        String accessToken = tokenService.createToken(loginUser);

        AjaxResult ajax = AjaxResult.success();
        ajax.put("token", accessToken);
        ajax.put("refreshToken", loginUser.getRefreshToken());
        return ajax;
    }
}
