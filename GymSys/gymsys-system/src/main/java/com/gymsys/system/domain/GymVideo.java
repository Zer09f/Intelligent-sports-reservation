package com.gymsys.system.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.gymsys.common.annotation.Excel;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教学视频对象 gym_video
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_video")
public class GymVideo extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "video_id", type = IdType.AUTO)
    private Long videoId;

    @Excel(name = "视频标题")
    private String title;

    @Excel(name = "内容描述")
    private String description;

    @Excel(name = "分类")
    private String category;

    @Excel(name = "视频链接")
    private String videoUrl;

    @Excel(name = "封面链接")
    private String coverUrl;

    @Excel(name = "时长")
    private String duration;

    @Excel(name = "作者ID")
    private Long authorId;

    @Excel(name = "作者名")
    private String authorName;

    @Excel(name = "观看次数")
    private Integer views;

    @Excel(name = "状态", readConverterExp = "0=待审核,1=审核通过,2=驳回")
    private Integer status;

    @Excel(name = "驳回原因")
    private String rejectReason;
}
