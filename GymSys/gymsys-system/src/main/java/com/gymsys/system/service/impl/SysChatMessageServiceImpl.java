package com.gymsys.system.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.gymsys.system.domain.SysChatMessage;
import com.gymsys.system.mapper.SysChatMessageMapper;
import com.gymsys.system.service.ISysChatMessageService;
import org.springframework.stereotype.Service;

/**
 * AI聊天历史记录Service业务层处理
 */
@Service
public class SysChatMessageServiceImpl extends ServiceImpl<SysChatMessageMapper, SysChatMessage>
        implements ISysChatMessageService {
}
