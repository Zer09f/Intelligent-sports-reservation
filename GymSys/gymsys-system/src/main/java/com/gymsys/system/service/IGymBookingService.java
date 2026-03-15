package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymBooking;

/**
 * 预约订单 服务层
 */
public interface IGymBookingService {
    List<GymBooking> selectBookingListWithDetail(GymBooking booking);

    List<GymBooking> selectBookingDetailByUserId(Long userId, Integer status);

    GymBooking selectBookingByCheckInCode(String code);

    GymBooking selectBookingById(Long bookingId);

    int updateBookingCheckIn(Long bookingId);

    int updateBookingCancel(Long bookingId, String cancelReason);

    int createBooking(GymBooking booking);

    int payBooking(Long bookingId, Integer payType);

    List<String> selectBookedSlots(Long courtId, String bookingDate);

    /**
     * 超时未支付自动取消
     */
    public int autoExpireBookings();

    /**
     * 将已支付但时间过期的订单置为已过期 (状态=6)
     */
    public int autoExpirePaidBookings();
}
