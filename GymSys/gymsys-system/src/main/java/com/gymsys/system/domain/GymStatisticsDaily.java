package com.gymsys.system.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.gymsys.common.annotation.Excel;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 每日统计对象 gym_statistics_daily
 *
 * 注意：该表只有 create_time，没有 update_time / create_by / update_by / remark
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_statistics_daily")
public class GymStatisticsDaily extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "stat_id", type = IdType.AUTO)
    private Long statId;

    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "统计日期", width = 30, dateFormat = "yyyy-MM-dd")
    private Date statDate;

    @Excel(name = "总营收")
    private BigDecimal totalRevenue;

    @Excel(name = "总订单数")
    private Integer totalOrders;

    @Excel(name = "有效订单数")
    private Integer validOrders;

    @Excel(name = "取消订单数")
    private Integer cancelOrders;

    @Excel(name = "新增用户数")
    private Integer newUsers;

    @Excel(name = "活跃用户数")
    private Integer activeUsers;

    private Long topVenueId;

    // ---------- 屏蔽 BaseEntity 中表里不存在的字段 ----------

    @TableField(exist = false)
    private String createBy;

    @TableField(exist = false)
    private String updateBy;

    @TableField(exist = false)
    private Date updateTime;

    @TableField(exist = false)
    private String remark;

    // ---------- 非持久化 ----------

    @TableField(exist = false)
    private String topVenueName;
}
