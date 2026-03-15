package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.common.utils.SecurityUtils;
import com.gymsys.common.utils.StringUtils;
import com.gymsys.system.domain.GymBooking;
import com.gymsys.system.service.IGymBookingService;
import com.gymsys.system.service.ISysConfigService;
import com.gymsys.system.domain.GymReview;
import com.gymsys.system.mapper.GymReviewMapper;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * 预约订单 Controller
 */
@RestController
@RequestMapping("/gym/booking")
public class GymBookingController extends BaseController {

    @Autowired
    private IGymBookingService bookingService;

    @Autowired
    private ISysConfigService configService;

    @Autowired
    private GymReviewMapper reviewMapper;

    /**
     * 管理端 - 订单列表（关联场馆名、场地名、用户昵称）
     */
    @PreAuthorize("@ss.hasPermi('gym:booking:list')")
    @GetMapping("/list")
    public TableDataInfo list(GymBooking booking) {
        bookingService.autoExpirePaidBookings(); // 获取前先同步一下过期状态
        startPage();
        List<GymBooking> list = bookingService.selectBookingListWithDetail(booking);
        return getDataTable(list);
    }

    /**
     * 管理端 - 获取订单详情
     */
    @PreAuthorize("@ss.hasPermi('gym:booking:query')")
    @GetMapping("/{bookingId}")
    public AjaxResult getInfo(@PathVariable Long bookingId) {
        return success(bookingService.selectBookingById(bookingId));
    }

    /**
     * 管理端 - 核销码验证
     */
    @PreAuthorize("@ss.hasPermi('gym:booking:edit')")
    @GetMapping("/verify/{code}")
    public AjaxResult verify(@PathVariable String code) {
        bookingService.autoExpirePaidBookings(); // 同步过期状态
        GymBooking booking = bookingService.selectBookingByCheckInCode(code);
        if (booking == null) {
            return error("核销码无效或订单不存在(可能是订单已过期)");
        }
        if (booking.getStatus() == 6) {
            return error("订单已过期，不可核销");
        }

        // 校验严格核销模式
        String strictVerify = configService.selectConfigByKey("gym.booking.strict_verify");
        if (StringUtils.isNotEmpty(strictVerify) && "true".equalsIgnoreCase(strictVerify)) {
            try {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                String startStr = new SimpleDateFormat("yyyy-MM-dd").format(booking.getBookingDate()) + " " + booking.getStartTime();
                Date startDate = sdf.parse(startStr);
                long diffMinutes = (System.currentTimeMillis() - startDate.getTime()) / (1000 * 60);

                if (Math.abs(diffMinutes) > 30) {
                    return error(diffMinutes < -30 ? "尚未进入核销时段，请在预约开始前30分钟内或开始后核销" : "核销已超时（仅允许在预约开始前后30分钟内核销）");
                }
            } catch (Exception e) {
                return error("时间校验失败");
            }
        }
        return success(booking);
    }

    /**
     * 管理端 - 确认核销
     */
    @PreAuthorize("@ss.hasPermi('gym:booking:edit')")
    @Log(title = "预约核销", businessType = BusinessType.UPDATE)
    @PutMapping("/checkIn/{bookingId}")
    public AjaxResult checkIn(@PathVariable Long bookingId) {
        return toAjax(bookingService.updateBookingCheckIn(bookingId));
    }

    /**
     * 用户端 - 我的订单（含场馆/场地名称），支持按状态过滤
     */
    @GetMapping("/my")
    public TableDataInfo myBookings(@RequestParam(required = false) Integer status) {
        bookingService.autoExpirePaidBookings(); // 获取前同步过期状态
        startPage();
        Long userId = SecurityUtils.getUserId();
        List<GymBooking> list = bookingService.selectBookingDetailByUserId(userId, status);
        return getDataTable(list);
    }

    /**
     * 用户端 - 取消订单
     */
    @Log(title = "取消预约", businessType = BusinessType.UPDATE)
    @PutMapping("/cancel/{bookingId}")
    public AjaxResult cancel(@PathVariable Long bookingId, @RequestBody(required = false) GymBooking param) {
        GymBooking existing = bookingService.selectBookingById(bookingId);
        if (existing == null || !existing.getUserId().equals(SecurityUtils.getUserId())) {
            return error("订单不存在");
        }
        if (existing.getStatus() != 0 && existing.getStatus() != 1) {
            return error("该订单状态不允许取消");
        }
        String reason = (param != null && StringUtils.isNotEmpty(param.getCancelReason())) ? param.getCancelReason()
                : "用户取消";

        return toAjax(bookingService.updateBookingCancel(bookingId, reason));
    }

    /**
     * 用户端 - 创建预约
     */
    @Log(title = "创建预约", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult create(@RequestBody GymBooking booking) {
        booking.setUserId(SecurityUtils.getUserId());
        booking.setUserPhone(SecurityUtils.getLoginUser().getUser().getPhonenumber());
        try {
            int rows = bookingService.createBooking(booking);
            if (rows > 0) {
                AjaxResult ajax = AjaxResult.success("预约成功");
                ajax.put("bookingNo", booking.getBookingNo());
                ajax.put("checkInCode", booking.getCheckInCode());
                ajax.put("bookingId", booking.getBookingId());
                return ajax;
            }
            return error("预约失败");
        } catch (RuntimeException e) {
            return error(e.getMessage());
        }
    }

    /**
     * 用户端 - 模拟支付
     */
    @Log(title = "订单支付", businessType = BusinessType.UPDATE)
    @PutMapping("/pay/{bookingId}")
    public AjaxResult pay(@PathVariable Long bookingId, @RequestParam Integer payType) {
        GymBooking existing = bookingService.selectBookingById(bookingId);
        if (existing == null || !existing.getUserId().equals(SecurityUtils.getUserId())) {
            return error("订单不存在");
        }
        if (existing.getStatus() != 0) {
            return error("该订单不是待支付状态");
        }
        int rows = bookingService.payBooking(bookingId, payType);
        if (rows > 0) {
            com.gymsys.framework.websocket.WebSocketServer.sendInfo("refresh_booking");
            return success("支付成功");
        }
        return error("支付失败");
    }

    /**
     * 用户端 - 查询某场地某天已被预约的时段
     */
    @GetMapping("/bookedSlots")
    public AjaxResult bookedSlots(@RequestParam Long courtId, @RequestParam String bookingDate) {
        java.util.List<String> slots = bookingService.selectBookedSlots(courtId, bookingDate);
        return success(slots);
    }

    /**
     * 用户端 - 查询当前用户的评价列表
     */
    @GetMapping("/myReviews")
    public TableDataInfo myReviews() {
        Long userId = SecurityUtils.getUserId();
        GymReview query = new GymReview();
        query.setUserId(userId);
        startPage();
        java.util.List<GymReview> list = reviewMapper.selectReviewList(query);
        return getDataTable(list);
    }

    /**
     * 用户端 - 对已核销订单进行评价
     */
    @Log(title = "订单评价", businessType = BusinessType.INSERT)
    @PostMapping("/review")
    public AjaxResult review(@RequestBody GymReview review) {
        Long userId = SecurityUtils.getUserId();
        review.setUserId(userId);

        // 检查是否已评价
        if (reviewMapper.checkReviewExists(review.getBookingId(), userId) > 0) {
            return error("您已经评价过该订单");
        }

        GymBooking existing = bookingService.selectBookingById(review.getBookingId());
        if (existing == null || !existing.getUserId().equals(userId) || existing.getStatus() != 2) {
            return error("订单不存在或未核销不能评价");
        }

        review.setVenueId(existing.getVenueId());
        review.setStatus("0");
        review.setCreateTime(new java.util.Date());
        reviewMapper.insertReview(review);
        return success("评价成功");
    }
}
