package com.gymsys.system.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.gymsys.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 运动类型对象 gym_sport_type
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("gym_sport_type")
public class GymSportType extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @TableId(value = "sport_type_id", type = IdType.AUTO)
    private Long sportTypeId;

    private String typeName;

    private String icon;

    private Integer sortOrder;

    private String status;
}
