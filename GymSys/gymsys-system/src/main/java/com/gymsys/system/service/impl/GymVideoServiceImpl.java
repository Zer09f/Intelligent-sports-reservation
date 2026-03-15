package com.gymsys.system.service.impl;

import java.util.List;
import com.gymsys.common.utils.DateUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.mapper.GymVideoMapper;
import com.gymsys.system.domain.GymVideo;
import com.gymsys.system.service.IGymVideoService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;

@Service
public class GymVideoServiceImpl extends ServiceImpl<GymVideoMapper, GymVideo> implements IGymVideoService {

    @Autowired
    private GymVideoMapper videoMapper;

    @Override
    public GymVideo selectVideoById(Long videoId) {
        return videoMapper.selectById(videoId);
    }

    @Override
    public List<GymVideo> selectVideoList(GymVideo video) {
        return videoMapper.selectVideoList(video);
    }

    @Override
    public int auditVideo(Long videoId, Integer status, String rejectReason) {
        GymVideo video = new GymVideo();
        video.setVideoId(videoId);
        video.setStatus(status);
        if (status == 2) { // 驳回
            video.setRejectReason(rejectReason);
        } else {
            video.setRejectReason("");
        }
        video.setUpdateTime(DateUtils.getNowDate());
        return videoMapper.updateById(video);
    }

    @Override
    public int increaseViews(Long videoId) {
        return videoMapper.increaseViews(videoId);
    }
}
