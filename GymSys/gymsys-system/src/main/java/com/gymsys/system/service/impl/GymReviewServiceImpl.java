package com.gymsys.system.service.impl;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.gymsys.system.domain.GymReview;
import com.gymsys.system.mapper.GymReviewMapper;
import com.gymsys.system.service.IGymReviewService;
import com.gymsys.common.utils.DateUtils;

/**
 * 评价记录 服务层实现
 */
@Service
public class GymReviewServiceImpl implements IGymReviewService {

    @Autowired
    private GymReviewMapper reviewMapper;

    @Override
    public List<GymReview> selectReviewList(GymReview review) {
        return reviewMapper.selectReviewList(review);
    }

    @Override
    public GymReview selectReviewById(Long reviewId) {
        return reviewMapper.selectReviewById(reviewId);
    }

    @Override
    public int replyReview(Long reviewId, String reply) {
        GymReview review = new GymReview();
        review.setReviewId(reviewId);
        review.setReply(reply);
        review.setReplyTime(DateUtils.getNowDate());
        return reviewMapper.updateReview(review);
    }

    @Override
    public int changeStatus(Long reviewId, String status) {
        GymReview review = new GymReview();
        review.setReviewId(reviewId);
        review.setStatus(status);
        return reviewMapper.updateReview(review);
    }

    @Override
    public int deleteReviewByIds(Long[] reviewIds) {
        return reviewMapper.deleteReviewByIds(reviewIds);
    }
}
