package com.gymsys.web.ai;

import com.gymsys.system.domain.GymVenue;
import com.gymsys.system.service.IGymVenueService;
import dev.langchain4j.agent.tool.P;
import dev.langchain4j.agent.tool.Tool;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.domain.GymBooking;
import com.gymsys.common.core.domain.entity.SysUser;
import com.gymsys.system.mapper.SysUserMapper;
import com.gymsys.system.service.IGymCourtService;
import com.gymsys.system.service.IGymBookingService;
import com.gymsys.system.service.IGymTimeSlotService;
import com.gymsys.system.domain.GymTimeSlot;

@Component("gymAiTools")
@Slf4j
public class GymAiTools {

    @Autowired
    private IGymVenueService gymVenueService;

    @Autowired
    private IGymCourtService gymCourtService;

    @Autowired
    private IGymBookingService gymBookingService;

    @Autowired
    private SysUserMapper sysUserMapper;

    @Autowired
    private IGymTimeSlotService timeSlotService;

    @Tool(name = "查询热门场馆", value = "这是一个查询热门场馆的方法，默认查询前五条热门场馆，" +
            "默认查询完成后提示用户可以输入查询条数，当用户输入查询条数后，根据用户的查询条数进行查询")
    public String queryHotVenues(@P("查询条数") Integer count) {
        log.info("查询热门场馆 AI Tool 被调用, count:{}", count);
        if (count == null || count <= 0) {
            count = 5;
        }

        try {
            // 直接调用专为大模型“热门场馆”设计、带预约次数降序排序和数据聚合的新接口
            List<GymVenue> venues = gymVenueService.selectHotVenuesByBookingCount(count);

            if (venues == null || venues.isEmpty()) {
                return "抱歉，目前系统暂无开放的场馆信息。";
            }

            StringBuilder sb = new StringBuilder();
            sb.append("查询成功！为您展示前 ").append(venues.size()).append(" 条热门场馆信息（按历史预约量排名）：\n");

            for (int i = 0; i < venues.size(); i++) {
                GymVenue v = venues.get(i);
                sb.append(i + 1).append(". ").append(v.getVenueName());

                // 拼接被预约的热度次数
                if (v.getBookingCount() != null && v.getBookingCount() > 0) {
                    sb.append(" (🔥 历史被预约 ").append(v.getBookingCount()).append(" 次)");
                } else {
                    sb.append(" (🔥 暂无预约记录)");
                }

                // 拼接地址等额外信息
                if (v.getAddress() != null && !v.getAddress().isEmpty()) {
                    sb.append("\n   📍 地址: ").append(v.getAddress());
                }
                sb.append("\n");
            }

            sb.append("\n💡 提示：如需查看更详细信息或进行预约，请指引用户前往页面菜单「场馆预约」操作。");
            return sb.toString();
        } catch (Exception e) {
            log.error("查询热门场馆工具执行失败", e);
            return "数据库查询失败，热榜加载错误，请稍后重试。";
        }
    }

    @Tool(name = "查询可用预订时段", value = "帮助用户查询指定场馆、场地在特定日期的空闲可用时段。参数：场馆名称、场地名称（独立场馆填'无'）、日期（yyyy-MM-dd）。系统会自动列出所有尚未被预约且在营业时间内的时段。")
    public String queryAvailableSlots(
            @P("场馆名称，如'清华大学综合体育馆'") String venueName,
            @P("场地类型或名称，如'羽毛球1号场地'。如果是独立场馆无具体场地，请传入'无'") String courtName,
            @P("查询日期，格式yyyy-MM-dd，如'2024-05-20'") String bookingDate) {
        log.info("AI查询可用时段工具被调用, venue:{}, court:{}, date:{}", venueName, courtName, bookingDate);
        try {
            // 匹配场馆
            GymVenue queryVenue = new GymVenue();
            queryVenue.setVenueName(venueName);
            List<GymVenue> venues = gymVenueService.selectVenueListWithStats(queryVenue);
            if (venues == null || venues.isEmpty())
                return "未找到名称包含 '" + venueName + "' 的场馆。";
            GymVenue targetVenue = venues.get(0);

            // 匹配场地
            GymCourt targetCourt = null;
            GymCourt queryCourt = new GymCourt();
            queryCourt.setVenueId(targetVenue.getVenueId());
            if (courtName != null && !courtName.trim().isEmpty() && !"无".equals(courtName)) {
                queryCourt.setCourtName(courtName);
            }
            List<GymCourt> courts = gymCourtService.selectCourtListWithDetail(queryCourt);
            if (courts == null || courts.isEmpty())
                return "在该场馆下未找到相关场地。";
            targetCourt = courts.get(0);

            // 生成/获取时段
            Date bDate = new SimpleDateFormat("yyyy-MM-dd").parse(bookingDate);
            timeSlotService.generateSlotsIfAbsent(targetCourt.getCourtId(), bDate);

            // 查询状态为0（空闲）的时段
            GymTimeSlot slotQuery = new GymTimeSlot();
            slotQuery.setCourtId(targetCourt.getCourtId());
            slotQuery.setSlotDate(bDate);
            slotQuery.setStatus(0);
            List<GymTimeSlot> availableSlots = timeSlotService.selectTimeSlotList(slotQuery);

            if (availableSlots == null || availableSlots.isEmpty()) {
                return "抱歉，" + targetVenue.getVenueName() + " - " + targetCourt.getCourtName() + " 在 " + bookingDate
                        + " 已无空闲时段。";
            }

            StringBuilder sb = new StringBuilder();
            sb.append("为您找到 ").append(targetVenue.getVenueName()).append(" (").append(targetCourt.getCourtName())
                    .append(") 在 ").append(bookingDate).append(" 的可用时段：\n");
            for (GymTimeSlot s : availableSlots) {
                sb.append("✅ ").append(s.getStartTime()).append(" - ").append(s.getEndTime()).append(" (￥")
                        .append(s.getPrice()).append(")\n");
            }
            sb.append("\n💡 您可以直接告诉我您想预约的时段，例如：“帮我预约 10:00-11:00”。");
            return sb.toString();
        } catch (Exception e) {
            return "查询出错：" + e.getMessage();
        }
    }

    @Tool(name = "预订场馆", value = "帮助用户预订指定的场馆场地。由于系统已自动关联当前用户，如果未特别指定手机号，直接使用系统隐藏下发的默认登录手机号。如果是独立场馆（如游泳馆），无需提供具体场地名称（请传入'无'）。需要参数：场馆名称、场地类型或名称（独立场馆填'无'）、预订日期（yyyy-MM-dd格式，如2024-05-20）、预订时段（HH:mm-HH:mm格式，如 09:00-10:00）以及用户的手机号码。")
    public String bookVenue(
            @P("场馆名称，如'清华大学综合体育馆'") String venueName,
            @P("场地类型或名称，如'羽毛球1号场地'。如果是独立场馆无具体场地，请传入'无'") String courtName,
            @P("预订日期，格式yyyy-MM-dd，如'2024-05-20'") String bookingDate,
            @P("预订时段，格式HH:mm-HH:mm，如'10:00-11:00'") String bookingSlot,
            @P("预订人的手机号码（若用户未明说请直接提取系统提示里的默认手机号）") String userPhone) {

        log.info("AI预订场馆工具被调用, venue:{}, court:{}, date:{}, slot:{}, phone:{}", venueName, courtName, bookingDate,
                bookingSlot, userPhone);

        try {
            // 1. 用户核验
            if (userPhone == null || userPhone.trim().isEmpty()) {
                return "请提供您的手机号码以便我为您完成预订。";
            }
            SysUser queryUser = new SysUser();
            queryUser.setPhonenumber(userPhone);
            // 注意：此处必须直接用 Mapper 查询，绕过 Service 层的 @DataScope AOP 拦截，因为 AI 异步线程无
            // SecurityContext
            List<SysUser> users = sysUserMapper.selectUserList(queryUser);
            if (users == null || users.isEmpty()) {
                return "未找到手机号为 " + userPhone + " 的注册用户，请确认您提供的手机号码是否正确。";
            }
            SysUser currentUser = users.get(0);

            // 2. 匹配场馆
            GymVenue queryVenue = new GymVenue();
            queryVenue.setVenueName(venueName);
            List<GymVenue> venues = gymVenueService.selectVenueListWithStats(queryVenue);
            if (venues == null || venues.isEmpty()) {
                return "未找到名称包含 '" + venueName + "' 的场馆，请提醒用户确认场馆名称。";
            }
            GymVenue targetVenue = venues.get(0);

            // 3. 匹配场地
            GymCourt targetCourt = null;
            if (courtName != null && !courtName.trim().isEmpty() && !"无".equals(courtName)) {
                GymCourt queryCourt = new GymCourt();
                queryCourt.setVenueId(targetVenue.getVenueId());
                queryCourt.setCourtName(courtName);
                List<GymCourt> courts = gymCourtService.selectCourtListWithDetail(queryCourt);
                if (courts == null || courts.isEmpty()) {
                    // 退一步，按运动类型名称或编号检查
                    GymCourt typeCourt = new GymCourt();
                    typeCourt.setVenueId(targetVenue.getVenueId());
                    typeCourt.setCourtName(courtName);
                    courts = gymCourtService.selectCourtListWithDetail(typeCourt);
                }
                if (courts != null && !courts.isEmpty()) {
                    targetCourt = courts.get(0);
                } else {
                    return "在场馆 '" + targetVenue.getVenueName() + "' 中未找到名称或类型为 '" + courtName + "' 的场地。";
                }
            } else {
                // 没有提供 courtName，或者传入了"无"，默认取这个场馆下的第一个可用场地（适用于独立场馆）
                GymCourt queryCourt = new GymCourt();
                queryCourt.setVenueId(targetVenue.getVenueId());
                List<GymCourt> courts = gymCourtService.selectCourtListWithDetail(queryCourt);
                if (courts != null && !courts.isEmpty()) {
                    targetCourt = courts.get(0);
                } else {
                    return "场馆 '" + targetVenue.getVenueName() + "' 下暂无场地可供预订。";
                }
            }

            // 4. 解析时间槽
            if (bookingSlot == null || !bookingSlot.contains("-")) {
                return "预订时段格式不正确，需满足 HH:mm-HH:mm 的格式，例如 10:00-11:00。";
            }
            String[] times = bookingSlot.split("-");
            String startTime = times[0].trim();
            String endTime = times[1].trim();

            Date bDate = new SimpleDateFormat("yyyy-MM-dd").parse(bookingDate);

            // 5. 封装并执行预订
            GymBooking booking = new GymBooking();
            booking.setVenueId(targetVenue.getVenueId());
            booking.setCourtId(targetCourt.getCourtId());
            booking.setBookingDate(bDate);
            booking.setStartTime(startTime);
            booking.setEndTime(endTime);
            booking.setUserId(currentUser.getUserId());
            booking.setUserPhone(currentUser.getPhonenumber());
            booking.setAmount(targetCourt.getPriceDefault()); // 默认采用场地的初始金额

            gymBookingService.createBooking(booking);

            return "预订成功！您（手机尾号" + userPhone.substring(userPhone.length() - 4) + "）已成功预订【" + targetVenue.getVenueName()
                    + "】的，【" + targetCourt.getCourtName() + "】。预订时间为：" + bookingDate + " " + bookingSlot + "。 订单号："
                    + booking.getBookingNo() + "。请提醒用户前往订单中心进行支付或者你可以直接对我说支付订单为xxx的订单进行确定。";

        } catch (java.text.ParseException e) {
            log.warn("日期格式错误: {}", bookingDate);
            return "预订日期格式必须为 yyyy-MM-dd，如 2024-05-20。";
        } catch (RuntimeException e) {
            log.error("预订被拒绝: {}", e.getMessage());
            return "预订失败：" + e.getMessage();
        } catch (Exception e) {
            return "对不起，系统内部发生错误，预订未能成功，请稍后再试。";
        }
    }

    @Tool(name = "获取待支付订单详情", value = "在用户想要支付订单时调用此方法。需要参数：订单号（BookingNo）。返回订单的场馆、场地、日期、时段、金额等摘要，用于前端弹出确认框。")
    public String getPaymentInfo(@P("待支付的订单号") String bookingNo) {
        log.info("AI获取支付详情工具被调用, bookingNo:{}", bookingNo);
        if (bookingNo == null || bookingNo.trim().isEmpty()) {
            return "请提供要支付的订单号。";
        }
        try {
            GymBooking queryBooking = new GymBooking();
            queryBooking.setBookingNo(bookingNo);
            List<GymBooking> bookings = gymBookingService.selectBookingListWithDetail(queryBooking);
            if (bookings == null || bookings.isEmpty()) {
                return "未找到订单号为 '" + bookingNo + "' 的记录，请核对。";
            }
            GymBooking target = bookings.get(0);
            if (target.getStatus() != 0) {
                return "该订单（" + bookingNo + "）当前不可支付（可能由于已支付、已取消或超时）。";
            }
            // 返回包含特定标识的 JSON 摘要，前端拦截器会识别此 TYPE
            return "PAYMENT_CONFIRM:{\"bookingNo\":\"" + target.getBookingNo() + "\",\"venueName\":\""
                    + target.getVenueName()
                    + "\",\"courtName\":\"" + target.getCourtName() + "\",\"bookingDate\":\""
                    + new SimpleDateFormat("yyyy-MM-dd").format(target.getBookingDate())
                    + "\",\"timeSlot\":\"" + target.getStartTime() + " - " + target.getEndTime() + "\",\"amount\":"
                    + target.getAmount() + "}";
        } catch (Exception e) {
            log.error("获取支付信息报错", e);
            return "对不起，获取订单详情失败。";
        }
    }

    @Tool(name = "确认支付订单", value = "仅当用户在弹出的支付确认框中点击“确认支付”后由前端系统指令触发。严禁在未弹出确认框前直接调用。需要订单号。")
    public String payBooking(@P("预约订单号") String bookingNo) {
        log.info("AI支付订单工具被调用, bookingNo:{}", bookingNo);

        if (bookingNo == null || bookingNo.trim().isEmpty()) {
            return "请提供要支付的订单号。";
        }

        try {
            // 1. 查找订单
            GymBooking queryBooking = new GymBooking();
            queryBooking.setBookingNo(bookingNo);
            List<GymBooking> bookings = gymBookingService.selectBookingListWithDetail(queryBooking);

            if (bookings == null || bookings.isEmpty()) {
                return "未找到订单号为 '" + bookingNo + "' 的预约记录，请核对订单号。";
            }

            GymBooking targetBooking = bookings.get(0);

            // 2. 状态检查
            if (targetBooking.getStatus() != 0) {
                String statusDesc = "未知";
                switch (targetBooking.getStatus()) {
                    case 1:
                        statusDesc = "已支付";
                        break;
                    case 2:
                        statusDesc = "已核销";
                        break;
                    case 3:
                        statusDesc = "已取消";
                        break;
                    case 4:
                        statusDesc = "退款中";
                        break;
                    case 5:
                        statusDesc = "已退款";
                        break;
                }
                return "订单号 " + bookingNo + " 当前状态为【" + statusDesc + "】，无法执行支付操作。";
            }

            // 3. 执行支付
            // 注意：此处 payMethod 由前端根据用户在弹窗的选择传入（默认或指定）
            int rows = gymBookingService.payBooking(targetBooking.getBookingId(), 1);

            if (rows > 0) {
                return "✅ 支付确认成功！订单 " + bookingNo + " 已处理完成。\n\n" +
                        "🎫 核销码：**" + targetBooking.getCheckInCode() + "**\n" +
                        "📍 场馆： " + targetBooking.getVenueName() + "\n" +
                        "🕒 预约时间：" + new SimpleDateFormat("yyyy-MM-dd").format(targetBooking.getBookingDate()) + " "
                        + targetBooking.getStartTime() + "\n\n" +
                        "您可以凭此核销码前往场馆。祝您运动愉快！😊";
            } else {
                return "支付处理未生效，请稍后重试或前往订单中心手动操作。";
            }

        } catch (Exception e) {
            log.error("AI 支付订单报错", e);
            return "对不起，支付系统发生内部错误，请稍后重试。";
        }
    }
}
