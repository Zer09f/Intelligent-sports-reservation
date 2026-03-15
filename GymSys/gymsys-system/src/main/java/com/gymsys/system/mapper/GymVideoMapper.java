package com.gymsys.system.mapper;

import com.gymsys.system.domain.GymVideo;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
import java.util.List;

/**
 * 教学视频Mapper接口
 */
@Mapper
public interface GymVideoMapper extends BaseMapper<GymVideo> {

    /**
     * 查询视频列表
     */
    public List<GymVideo> selectVideoList(GymVideo video);

    /**
     * 添加播放量
     */
    public int increaseViews(Long videoId);
}
