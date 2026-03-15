package com.gymsys.common.enums.code;

import lombok.AllArgsConstructor;
import lombok.Getter;

@AllArgsConstructor
@Getter
public enum BusinessCode implements ResultCode {
    EMAIL_EXIST(10001, "邮箱已存在"),
    ;

    private final Integer code;
    private final String message;

    @Override
    public Integer getCode() {
        return this.code;
    }

    @Override
    public String getMessage() {
        return this.message;
    }
}
