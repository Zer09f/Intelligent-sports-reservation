package com.gymsys.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.gymsys.system.domain.SysChatMessage;
import org.apache.ibatis.annotations.Mapper;

/**
 * AI聊天历史记录Mapper接口
 */
@Mapper
public interface SysChatMessageMapper extends BaseMapper<SysChatMessage> {
}
