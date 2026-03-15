package com.gymsys.system.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 场地时段库存对象 gym_time_slot
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_time_slot")
public class GymTimeSlot extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "slot_id", type = IdType.AUTO)
    private Long slotId;

    private Long courtId;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private Date slotDate;

    private String startTime;

    private String endTime;

    private BigDecimal price;

    /** 状态(0=空闲, 1=锁定, 2=已预约, 3=已关闭) */
    private Integer status;

    private Integer lockVersion;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date lockTime;

    /** 场馆ID (不映射数据表) */
    private Long venueId;

    /** 场馆名称 (不映射数据表) */
    private String venueName;

    /** 场地名称 (不映射数据表) */
    private String courtName;
}
