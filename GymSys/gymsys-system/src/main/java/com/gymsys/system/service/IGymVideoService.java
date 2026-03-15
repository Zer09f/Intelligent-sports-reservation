package com.gymsys.system.service;

import com.gymsys.system.domain.GymVideo;
import com.baomidou.mybatisplus.extension.service.IService;
import java.util.List;

/**
 * 教学视频Service接口
 */
public interface IGymVideoService extends IService<GymVideo> {

    /**
     * 查询视频
     */
    public GymVideo selectVideoById(Long videoId);

    /**
     * 查询视频列表
     */
    public List<GymVideo> selectVideoList(GymVideo video);

    /**
     * 审核视频
     */
    public int auditVideo(Long videoId, Integer status, String rejectReason);

    /**
     * 增加观看次数
     */
    public int increaseViews(Long videoId);
}
