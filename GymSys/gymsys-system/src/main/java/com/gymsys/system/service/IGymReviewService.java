package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymReview;

/**
 * 评价记录 服务层
 */
public interface IGymReviewService {

    /**
     * 查询评价列表
     */
    List<GymReview> selectReviewList(GymReview review);

    /**
     * 根据ID查询评价
     */
    GymReview selectReviewById(Long reviewId);

    /**
     * 回复评价
     */
    int replyReview(Long reviewId, String reply);

    /**
     * 隐藏/显示评价
     */
    int changeStatus(Long reviewId, String status);

    /**
     * 删除评价
     */
    int deleteReviewByIds(Long[] reviewIds);
}
