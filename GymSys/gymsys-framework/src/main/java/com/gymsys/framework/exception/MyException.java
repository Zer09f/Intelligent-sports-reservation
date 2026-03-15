package com.gymsys.framework.exception;

import com.gymsys.common.enums.code.ResultCode;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class MyException extends RuntimeException {
    private ResultCode resultCode;

    public MyException(ResultCode resultCode) {
        super(resultCode != null ? resultCode.getMessage() : "未知业务错误");
        this.resultCode = resultCode;
    }
}
