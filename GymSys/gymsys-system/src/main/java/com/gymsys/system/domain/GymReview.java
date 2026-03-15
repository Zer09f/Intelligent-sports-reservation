package com.gymsys.system.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.baomidou.mybatisplus.annotation.TableField;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 评价对象 gym_review
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_review")
public class GymReview extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "review_id", type = IdType.AUTO)
    private Long reviewId;

    private Long bookingId;

    private Long venueId;

    private Long userId;

    private Integer rating;

    private String comment;

    private String images;

    private String reply;

    private java.util.Date replyTime;

    private String status;

    @TableField(exist = false)
    private String venueName;

    @TableField(exist = false)
    private String courtName;

    @TableField(exist = false)
    private String userName;

    @TableField(exist = false)
    private String nickName;

    @TableField(exist = false)
    private String bookingNo;

    @TableField(exist = false)
    private Long courtId;
}
