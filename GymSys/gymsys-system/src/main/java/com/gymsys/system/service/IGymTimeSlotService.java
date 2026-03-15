package com.gymsys.system.service;

import java.util.Date;
import java.util.List;
import com.gymsys.system.domain.GymTimeSlot;

/**
 * 场地时段库存Service接口
 */
public interface IGymTimeSlotService {
    /**
     * 查询时段列表
     */
    public List<GymTimeSlot> selectTimeSlotList(GymTimeSlot timeSlot);

    /**
     * 在指定日期为场地生成时段（如果不存在）
     */
    public void generateSlotsIfAbsent(Long courtId, Date date);

    /**
     * 检查某个时间范围内的时段是否都可用
     */
    public boolean isRangeAvailable(Long courtId, Date date, String startTime, String endTime);

    /**
     * 查询时段
     */
    public GymTimeSlot selectTimeSlotById(Long slotId);

    /**
     * 修改时段
     */
    public int updateTimeSlot(GymTimeSlot timeSlot);

    /**
     * 批量删除时段
     */
    public int deleteTimeSlotByIds(Long[] slotIds);

    /**
     * 删除时段
     */
    public int deleteTimeSlotById(Long slotId);

    /**
     * 锁定/占用某个范围内的时段
     */
    public boolean lockSlots(Long courtId, Date date, String startTime, String endTime);
}
