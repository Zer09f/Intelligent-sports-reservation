package com.gymsys.web.task;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import com.gymsys.system.service.IGymBookingService;

/**
 * 预约支付超时自动取消任务
 * 每分钟扫描一次待支付且已超过支付截止时间的订单，自动取消并释放时段
 */
@Component
public class BookingExpireTask {

    private static final Logger log = LoggerFactory.getLogger(BookingExpireTask.class);

    @Autowired
    private IGymBookingService bookingService;

    /**
     * 每分钟执行一次
     */
    @Scheduled(fixedRate = 60_000)
    public void expireOverdueBookings() {
        try {
            int count = bookingService.autoExpireBookings();
            if (count > 0) {
                log.info("[支付超时] 已自动取消 {} 个超时未支付预约订单", count);
            }
        } catch (Exception e) {
            log.error("[支付超时] 自动取消任务执行异常", e);
        }
    }
}
