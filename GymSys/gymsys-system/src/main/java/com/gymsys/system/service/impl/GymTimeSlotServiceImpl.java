package com.gymsys.system.service.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.domain.GymTimeSlot;
import com.gymsys.system.domain.GymVenue;
import com.gymsys.system.mapper.GymCourtMapper;
import com.gymsys.system.mapper.GymTimeSlotMapper;
import com.gymsys.system.mapper.GymVenueMapper;
import com.gymsys.system.service.IGymTimeSlotService;

@Service
public class GymTimeSlotServiceImpl implements IGymTimeSlotService {
    private static final Logger log = LoggerFactory.getLogger(GymTimeSlotServiceImpl.class);

    @Autowired
    private GymTimeSlotMapper timeSlotMapper;

    @Autowired
    private GymCourtMapper courtMapper;

    @Autowired
    private GymVenueMapper venueMapper;

    @Override
    public List<GymTimeSlot> selectTimeSlotList(GymTimeSlot timeSlot) {
        return timeSlotMapper.selectTimeSlotList(timeSlot);
    }

    @Override
    public GymTimeSlot selectTimeSlotById(Long slotId) {
        return timeSlotMapper.selectTimeSlotById(slotId);
    }

    @Override
    public int updateTimeSlot(GymTimeSlot timeSlot) {
        timeSlot.setUpdateTime(new Date());
        return timeSlotMapper.updateTimeSlot(timeSlot);
    }

    @Override
    public int deleteTimeSlotByIds(Long[] slotIds) {
        return timeSlotMapper.deleteTimeSlotByIds(slotIds);
    }

    @Override
    public int deleteTimeSlotById(Long slotId) {
        return timeSlotMapper.deleteTimeSlotById(slotId);
    }

    @Override
    @Transactional
    public void generateSlotsIfAbsent(Long courtId, Date date) {
        String dateStr = new SimpleDateFormat("yyyy-MM-dd").format(date);

        // 检查是否已经生成过（如果已经有任何时段，说明初始化过了，不再重复生成，除非逻辑要求补全）
        List<GymTimeSlot> existing = timeSlotMapper.selectTimeSlotByCourtAndDate(courtId, dateStr);
        if (existing != null && !existing.isEmpty()) {
            return;
        }

        GymCourt court = courtMapper.selectCourtById(courtId);
        if (court == null)
            return;

        GymVenue venue = venueMapper.selectVenueById(court.getVenueId());
        String openTime = (venue != null && venue.getOpenTime() != null && !venue.getOpenTime().isEmpty())
                ? venue.getOpenTime()
                : "09:00";
        String closeTime = (venue != null && venue.getCloseTime() != null && !venue.getCloseTime().isEmpty())
                ? venue.getCloseTime()
                : "22:00";

        try {
            int startH = Integer.parseInt(openTime.split(":")[0]);
            int endH = Integer.parseInt(closeTime.split(":")[0]);

            // 按小时生成时段
            for (int h = startH; h < endH; h++) {
                GymTimeSlot slot = new GymTimeSlot();
                slot.setCourtId(courtId);
                slot.setSlotDate(date);
                slot.setStartTime(String.format("%02d:00", h));
                slot.setEndTime(String.format("%02d:00", h + 1));
                slot.setPrice(court.getPriceDefault());
                slot.setStatus(0); // 空闲
                timeSlotMapper.insertTimeSlot(slot);
            }
        } catch (Exception e) {
            log.error("生成时段失败", e);
        }
    }

    @Override
    public boolean isRangeAvailable(Long courtId, Date date, String startTime, String endTime) {
        // 1. 基本格式和时间逻辑校验
        if (startTime == null || endTime == null || startTime.compareTo(endTime) >= 0) {
            return false;
        }

        GymCourt court = courtMapper.selectCourtById(courtId);
        if (court == null)
            return false;

        GymVenue venue = venueMapper.selectVenueById(court.getVenueId());
        if (venue == null)
            return false;

        // 2. 营业时间校验
        String openTime = (venue.getOpenTime() != null && !venue.getOpenTime().isEmpty()) ? venue.getOpenTime()
                : "09:00";
        String closeTime = (venue.getCloseTime() != null && !venue.getCloseTime().isEmpty()) ? venue.getCloseTime()
                : "22:00";

        if (startTime.compareTo(openTime) < 0 || endTime.compareTo(closeTime) > 0) {
            return false; // 超出营业时间
        }

        // 3. 冲突校验
        try {
            String dateStr = new SimpleDateFormat("yyyy-MM-dd").format(date);
            int conflicts = timeSlotMapper.countConflictSlots(courtId, dateStr, startTime, endTime);
            return conflicts == 0;
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    @Transactional
    public boolean lockSlots(Long courtId, Date date, String startTime, String endTime) {
        String dateStr = new SimpleDateFormat("yyyy-MM-dd").format(date);
        List<GymTimeSlot> slots = timeSlotMapper.selectTimeSlotByCourtAndDate(courtId, dateStr);

        boolean allSuccess = true;
        for (GymTimeSlot slot : slots) {
            if (slot.getStartTime().compareTo(startTime) >= 0 && slot.getEndTime().compareTo(endTime) <= 0) {
                if (slot.getStatus() != 0) {
                    throw new RuntimeException("时段 " + slot.getStartTime() + " 已被占用");
                }
                // 改为循环更新状态
                if (timeSlotMapper.updateTimeSlotStatus(slot.getSlotId(), 2) <= 0) {
                    allSuccess = false;
                }
            }
        }
        return allSuccess;
    }
}
