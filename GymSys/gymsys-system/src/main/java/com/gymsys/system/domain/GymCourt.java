package com.gymsys.system.domain;

import java.math.BigDecimal;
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
 * 场地信息对象 gym_court
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_court")
public class GymCourt extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "court_id", type = IdType.AUTO)
    private Long courtId;

    @Excel(name = "场馆ID")
    private Long venueId;

    @Excel(name = "运动类型ID")
    private Long sportTypeId;

    @Excel(name = "场地名称")
    private String courtName;

    private String courtNumber;

    @Excel(name = "默认价格")
    private BigDecimal priceDefault;

    private String status;

    private Integer sortOrder;

    @TableLogic
    private String delFlag;

    // ---------- 非持久化 ----------

    @TableField(exist = false)
    private String venueName;

    @TableField(exist = false)
    private String sportTypeName;
}
