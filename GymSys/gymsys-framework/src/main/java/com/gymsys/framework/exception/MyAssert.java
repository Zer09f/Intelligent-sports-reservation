package com.gymsys.framework.exception;

import com.gymsys.common.enums.code.ResultCode;

public class MyAssert {
    public static void error(boolean expression, ResultCode resultCode) {
        if (expression) {
            throw new MyException(resultCode);
        }
    }
}
