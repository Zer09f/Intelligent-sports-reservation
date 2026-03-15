package com.gymsys.system.service.impl;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Random;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.gymsys.system.domain.GymBooking;
import com.gymsys.system.mapper.GymBookingMapper;
import com.gymsys.system.service.IGymBookingService;
import com.gymsys.system.service.IGymTimeSlotService;
import com.gymsys.system.service.ISysConfigService;
import com.gymsys.common.exception.ServiceException;
import com.gymsys.common.utils.StringUtils;

@Service
public class GymBookingServiceImpl implements IGymBookingService {

    @Autowired
    private GymBookingMapper bookingMapper;

    @Autowired
    private IGymTimeSlotService timeSlotService;

    @Autowired
    private ISysConfigService configService;

    @Override
    public List<GymBooking> selectBookingListWithDetail(GymBooking booking) {
        return bookingMapper.selectBookingListWithDetail(booking);
    }

    @Override
    public List<GymBooking> selectBookingDetailByUserId(Long userId, Integer status) {
        return bookingMapper.selectBookingDetailByUserId(userId, status);
    }

    @Override
    public GymBooking selectBookingByCheckInCode(String code) {
        return bookingMapper.selectBookingByCheckInCode(code);
    }

    @Override
    public GymBooking selectBookingById(Long bookingId) {
        return bookingMapper.selectBookingById(bookingId);
    }

    @Override
    public int updateBookingCheckIn(Long bookingId) {
        GymBooking booking = bookingMapper.selectBookingById(bookingId);
        if (booking == null) {
            throw new ServiceException("订单不存在");
        }

        // 校验核销时间开关
        String strictVerify = configService.selectConfigByKey("gym.booking.strict_verify");
        if (StringUtils.isNotEmpty(strictVerify) && "true".equalsIgnoreCase(strictVerify)) {
            validateCheckInTime(booking);
        }

        return bookingMapper.updateBookingCheckIn(bookingId);
    }

    /**
     * 校验核销时间（预约开始前后30分钟）
     */
    private void validateCheckInTime(GymBooking booking) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            String startStr = new SimpleDateFormat("yyyy-MM-dd").format(booking.getBookingDate()) + " " + booking.getStartTime();
            Date startDate = sdf.parse(startStr);
            long diffMinutes = (System.currentTimeMillis() - startDate.getTime()) / (1000 * 60);

            // 允许范围内：预约开始前30分钟 到 预约开始后30分钟
            if (Math.abs(diffMinutes) > 30) {
                if (diffMinutes < -30) {
                    throw new ServiceException("尚未进入核销时段，请在预约开始前30分钟内或开始后核销");
                } else {
                    throw new ServiceException("核销已超时（仅允许在预约开始前后30分钟内核销）");
                }
            }
        } catch (Exception e) {
            if (e instanceof ServiceException) throw (ServiceException) e;
            throw new ServiceException("时间格式错误，校验失败");
        }
    }

    @Override
    public int updateBookingCancel(Long bookingId, String cancelReason) {
        // 取消预约逻辑：如果涉及锁定，这里也应释放（视业务需求，通常已支付订单不轻易取消，待支付订单过期会自动处理）
        return bookingMapper.updateBookingCancel(bookingId, cancelReason);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int createBooking(GymBooking booking) {
        // 参数基本校验
        if (booking.getCourtId() == null || booking.getBookingDate() == null || booking.getStartTime() == null
                || booking.getEndTime() == null) {
            throw new RuntimeException("预约参数不完整（场馆、日期、起止时间不能为空）");
        }

        // 1. 确保该日期的场馆时段已生成
        timeSlotService.generateSlotsIfAbsent(booking.getCourtId(), booking.getBookingDate());

        // 2. 冲突检查：利用 GymTimeSlotService 进行范围可用性检查
        boolean isAvailable = timeSlotService.isRangeAvailable(
                booking.getCourtId(),
                booking.getBookingDate(),
                booking.getStartTime(),
                booking.getEndTime());

        if (!isAvailable) {
            throw new RuntimeException("该时段内部分或全部时段已被预约或不可用，请重新选择");
        }

        // 3. 锁定/标记这些时段为已预约 (状态2：booked)
        timeSlotService.lockSlots(
                booking.getCourtId(),
                booking.getBookingDate(),
                booking.getStartTime(),
                booking.getEndTime());

        // 生成订单号：日期 + 5位随机数
        String ymdStr = new SimpleDateFormat("yyyyMMdd").format(new Date());
        String randomStr = String.format("%05d", new Random().nextInt(100000));
        booking.setBookingNo(ymdStr + randomStr);

        // 生成唯一的6位核销码
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        Random rnd = new Random();
        String code = "";
        boolean isUnique = false;
        while (!isUnique) {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < 6; i++) {
                sb.append(chars.charAt(rnd.nextInt(chars.length())));
            }
            code = sb.toString();
            if (bookingMapper.checkCodeUnique(code) == 0) {
                isUnique = true;
            }
        }
        booking.setCheckInCode(code);

        // 默认状态：待支付 (0)
        if (booking.getStatus() == null) {
            booking.setStatus(0);
        }

        // 设置支付截止时间：当前时间 + 15分钟
        java.util.Calendar cal = java.util.Calendar.getInstance();
        cal.add(java.util.Calendar.MINUTE, 15);
        booking.setPayExpireTime(cal.getTime());

        return bookingMapper.insertBooking(booking);
    }

    @Override
    public int payBooking(Long bookingId, Integer payType) {
        return bookingMapper.updateBookingPay(bookingId, payType);
    }

    @Override
    public List<String> selectBookedSlots(Long courtId, String bookingDate) {
        return bookingMapper.selectBookedSlots(courtId, bookingDate);
    }

    @Override
    public int autoExpireBookings() {
        return bookingMapper.autoExpireBookings();
    }

    @Override
    public int autoExpirePaidBookings() {
        return bookingMapper.autoExpirePaidBookings();
    }
}
