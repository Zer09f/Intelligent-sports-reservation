package com.gymsys.system.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.gymsys.common.annotation.Excel;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 轮播图对象 gym_banner
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_banner")
public class GymBanner extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "banner_id", type = IdType.AUTO)
    private Long bannerId;

    @Excel(name = "标题")
    private String bannerTitle;

    @Excel(name = "图片地址")
    private String imageUrl;

    private String linkUrl;

    private Integer sortOrder;

    private String status;
}
