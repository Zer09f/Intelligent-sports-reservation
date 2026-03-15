package com.gymsys.web.controller.gym;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.system.service.IGymStatisticsDailyService;

/**
 * 运营仪表盘 Controller
 *
 * /summary → 实时汇总（总场馆数、今日预约、今日收入、总用户数、场馆排行）
 * /daily → 近7天按日+场馆维度明细（分页表格）
 */
@RestController
@RequestMapping("/gym/statistics")
public class GymStatisticsController extends BaseController {

    @Autowired
    private IGymStatisticsDailyService statisticsService;

    /**
     * 仪表盘汇总数据（实时查询业务表）
     */
    @PreAuthorize("@ss.hasPermi('gym:dashboard:list')")
    @GetMapping("/summary")
    public AjaxResult summary() {
        AjaxResult ajax = AjaxResult.success();

        // 四个核心指标
        ajax.put("totalVenues", statisticsService.countTotalVenues());
        ajax.put("todayBookings", statisticsService.countTodayBookings());
        ajax.put("totalUsers", statisticsService.countTotalUsers());

        // 今日收入
        Map<String, Object> revenueMap = statisticsService.sumTodayRevenue();
        Object rev = revenueMap != null ? revenueMap.get("todayRevenue") : 0;
        if (rev instanceof BigDecimal) {
            ajax.put("todayRevenue", ((BigDecimal) rev).doubleValue());
        } else {
            ajax.put("todayRevenue", rev);
        }

        // 场馆排行
        List<Map<String, Object>> ranking = statisticsService.selectVenueRanking();
        ajax.put("venueRanking", ranking);

        // 各场馆总收入（饼图）
        List<Map<String, Object>> venueRevenue = statisticsService.selectVenueRevenue();
        ajax.put("venueRevenue", venueRevenue);

        return ajax;
    }

    /**
     * 近7天按日期+场馆维度统计（返回 rows 格式，供前端表格使用）
     */
    @PreAuthorize("@ss.hasPermi('gym:dashboard:list')")
    @GetMapping("/daily")
    public TableDataInfo dailyList() {
        List<Map<String, Object>> list = statisticsService.selectDailyStatsByVenue();
        // 手动构造 TableDataInfo，因为数据已经是完整列表不需要分页
        TableDataInfo rspData = new TableDataInfo();
        rspData.setCode(0);
        rspData.setMsg("查询成功");
        rspData.setRows(list);
        rspData.setTotal(list.size());
        return rspData;
    }
}
