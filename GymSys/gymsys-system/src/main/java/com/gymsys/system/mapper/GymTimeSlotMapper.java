package com.gymsys.system.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.gymsys.system.domain.GymTimeSlot;

/**
 * 场地时段库存Mapper接口
 */
public interface GymTimeSlotMapper {
        /**
         * 查询时段列表
         */
        public List<GymTimeSlot> selectTimeSlotList(GymTimeSlot timeSlot);

        /**
         * 新增时段
         */
        public int insertTimeSlot(GymTimeSlot timeSlot);

        /**
         * 查询时段
         */
        public GymTimeSlot selectTimeSlotById(Long slotId);

        /**
         * 更新时段状态
         */
        public int updateTimeSlotStatus(@Param("slotId") Long slotId, @Param("status") Integer status);

        /**
         * 修改时段
         */
        public int updateTimeSlot(GymTimeSlot timeSlot);

        /**
         * 删除时段
         */
        public int deleteTimeSlotById(Long slotId);

        /**
         * 批量删除时段
         */
        public int deleteTimeSlotByIds(Long[] slotIds);

        /**
         * 批量更新时段状态
         */
        public int updateTimeSlotStatusBatch(@Param("slotIds") List<Long> slotIds, @Param("status") Integer status);

        /**
         * 根据场地和日期查询所有时段
         */
        public List<GymTimeSlot> selectTimeSlotByCourtAndDate(@Param("courtId") Long courtId,
                        @Param("slotDate") String slotDate);

        /**
         * 检查某段时间范围内是否存在冲突（非空闲状态）
         */
        public int countConflictSlots(@Param("courtId") Long courtId, @Param("slotDate") String slotDate,
                        @Param("startTime") String startTime, @Param("endTime") String endTime);
}
