package com.gymsys.system.mapper;

import java.util.List;
import com.gymsys.system.domain.GymBooking;
import org.apache.ibatis.annotations.Param;

/**
 * 预约订单 数据层
 */
public interface GymBookingMapper {

    /**
     * 查询订单列表（关联场馆名称、场地名称、用户昵称）
     */
    List<GymBooking> selectBookingListWithDetail(GymBooking booking);

    /**
     * 查询用户的订单列表（关联场馆名称、场地名称），可按状态过滤
     */
    List<GymBooking> selectBookingDetailByUserId(@Param("userId") Long userId, @Param("status") Integer status);

    /**
     * 通过核销码查询订单详情
     */
    GymBooking selectBookingByCheckInCode(@Param("code") String code);

    /**
     * 根据ID查询订单
     */
    GymBooking selectBookingById(@Param("bookingId") Long bookingId);

    /**
     * 更新订单状态（核销）
     */
    int updateBookingCheckIn(@Param("bookingId") Long bookingId);

    /**
     * 取消订单
     */
    int updateBookingCancel(@Param("bookingId") Long bookingId, @Param("cancelReason") String cancelReason);

    /**
     * 新增预约订单
     */
    int insertBooking(GymBooking booking);

    /**
     * 支付订单（更新状态+支付方式+支付时间）
     */
    int updateBookingPay(@Param("bookingId") Long bookingId, @Param("payType") Integer payType);

    /**
     * 查询冲突预约数量（同场地+同日期+同时段）
     */
    int countConflictBooking(@Param("courtId") Long courtId, @Param("bookingDate") String bookingDate,
            @Param("startTime") String startTime);

    /**
     * 查询某场地某天已被预约的时段列表
     */
    List<String> selectBookedSlots(@Param("courtId") Long courtId, @Param("bookingDate") String bookingDate);

    /**
     * 自动过期：将超时未支付的订单批量取消
     */
    int autoExpireBookings();

    /**
     * 将已支付但时间过期的订单置为已过期 (状态=6)
     */
    public int autoExpirePaidBookings();

    /**
     * 检查核销码是否唯一（返回查到的数量）
     */
    int checkCodeUnique(@Param("code") String code);
}
