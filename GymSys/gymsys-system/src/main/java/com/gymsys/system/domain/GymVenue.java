package com.gymsys.system.domain;

import java.math.BigDecimal;
import java.util.List;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import com.gymsys.common.annotation.Excel;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 场馆信息对象 gym_venue
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_venue")
public class GymVenue extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "venue_id", type = IdType.AUTO)
    private Long venueId;

    @Excel(name = "场馆名称")
    private String venueName;

    @Excel(name = "场馆类型", readConverterExp = "1=综合场馆,2=独立场地")
    private Integer venueType;

    @Excel(name = "运动类型ID")
    private Long sportTypeId;

    @Excel(name = "地址")
    private String address;

    private String coordinate;

    @Excel(name = "联系电话")
    private String phone;

    private String intro;

    private String images;

    private String openTime;

    private String closeTime;

    private String tags;

    private String facilities;

    private String bookingRule;

    private Integer cancelPolicy;

    private Integer reschedulePolicy;

    @Excel(name = "状态", readConverterExp = "0=正常,1=停用,2=维修中")
    private String status;

    @TableLogic
    private String delFlag;

    // ---------- 非持久化字段 ----------

    @TableField(exist = false)
    private Integer courtCount;

    @TableField(exist = false)
    private BigDecimal minPrice;

    @TableField(exist = false)
    private BigDecimal avgRating;

    /** 独立场地的默认价格（非持久化，新增时使用） */
    @TableField(exist = false)
    private BigDecimal priceDefault;

    /** 综合场馆新增时携带的场地列表（非持久化） */
    @TableField(exist = false)
    private List<GymCourt> courts;

    @TableField(exist = false)
    private String sportTypeName;

    /** 用于 AI 热榜统计，非持久化 */
    @TableField(exist = false)
    private Integer bookingCount;
}
