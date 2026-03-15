package com.gymsys.common.core.domain.model;

/**
 * 刷新令牌请求对象
 */
public class RefreshTokenRequest {
    /**
     * 刷新令牌
     */
    private String refreshToken;

    public String getRefreshToken() {
        return refreshToken;
    }

    public void setRefreshToken(String refreshToken) {
        this.refreshToken = refreshToken;
    }
}
