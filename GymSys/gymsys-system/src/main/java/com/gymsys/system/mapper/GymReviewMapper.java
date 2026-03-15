package com.gymsys.system.mapper;

import com.gymsys.system.domain.GymReview;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 评价数据层
 */
public interface GymReviewMapper {
    /**
     * 查询评价列表
     */
    List<GymReview> selectReviewList(GymReview review);

    /**
     * 检查是否已评价
     */
    int checkReviewExists(@Param("bookingId") Long bookingId, @Param("userId") Long userId);

    /**
     * 插入评价
     */
    int insertReview(GymReview review);

    /**
     * 根据ID查询评价
     */
    GymReview selectReviewById(Long reviewId);

    /**
     * 修改评价
     */
    int updateReview(GymReview review);

    /**
     * 批量删除评价
     */
    int deleteReviewByIds(Long[] reviewIds);
}
