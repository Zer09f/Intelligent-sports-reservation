package com.gymsys.system.mapper;

import java.util.List;
import java.util.Map;
import com.gymsys.system.domain.GymStatisticsDaily;

/**
 * 仪表盘统计 数据层
 *
 * 直接从业务表实时查询统计数据
 */
public interface GymStatisticsDailyMapper {

    /**
     * 查询统计列表（关联最热场馆名称）
     */
    List<GymStatisticsDaily> selectStatisticsWithVenueName(GymStatisticsDaily stat);

    /**
     * 查询全部统计（按日期升序）
     */
    List<GymStatisticsDaily> selectStatisticsList();

    /**
     * 实时统计：总场馆数（状态正常、未删除）
     */
    int countTotalVenues();

    /**
     * 实时统计：今日预约数
     */
    int countTodayBookings();

    /**
     * 实时统计：今日收入
     */
    Map<String, Object> sumTodayRevenue();

    /**
     * 实时统计：总用户数
     */
    int countTotalUsers();

    /**
     * 实时统计：场馆预约排行（前5）
     */
    List<Map<String, Object>> selectVenueRanking();

    /**
     * 实时统计：近7天每日+场馆维度的统计
     */
    List<Map<String, Object>> selectDailyStatsByVenue();

    /**
     * 实时统计：各场馆总收入（已支付+已核销）
     */
    List<Map<String, Object>> selectVenueRevenue();
}
