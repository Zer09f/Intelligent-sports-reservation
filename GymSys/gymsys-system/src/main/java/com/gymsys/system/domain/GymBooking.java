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
 * 预约订单对象 gym_booking
 *
 * 注意：gym_booking 表 没有 create_by / update_by / remark 列，
 * 需要用 @TableField(exist=false) 屏蔽 BaseEntity 继承的同名字段。
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_booking")
public class GymBooking extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "booking_id", type = IdType.AUTO)
    private Long bookingId;

    @Excel(name = "订单编号")
    private String bookingNo;

    private Long userId;

    @Excel(name = "手机号")
    private String userPhone;

    private Long courtId;

    private Long slotId;

    private Long venueId;

    @Excel(name = "金额")
    private BigDecimal amount;

    private Integer payType;

    @Excel(name = "状态", readConverterExp = "0=待支付,1=已支付,2=已核销,3=已取消,4=退款中,5=已退款,6=已过期")
    private Integer status;

    private String checkInCode;

    private String qrCode;

    private Integer bookingType;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date checkInTime;

    private String cancelReason;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private Date bookingDate;

    private String startTime;

    private String endTime;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date payTime;

    /** 支付截止时间（15分钟内未支付自动取消） */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date payExpireTime;

    // ---------- 屏蔽 BaseEntity 中表里不存在的字段 ----------

    @TableField(exist = false)
    private String createBy;

    @TableField(exist = false)
    private String updateBy;

    @TableField(exist = false)
    private String remark;

    // ---------- 非持久化 ----------

    @TableField(exist = false)
    private String venueName;

    @TableField(exist = false)
    private String courtName;

    @TableField(exist = false)
    private String nickName;

    @TableField(exist = false)
    private String userEmail;
}
