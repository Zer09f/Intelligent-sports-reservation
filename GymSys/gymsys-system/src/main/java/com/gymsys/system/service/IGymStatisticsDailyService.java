package com.gymsys.system.service;

import java.util.List;
import java.util.Map;
import com.gymsys.system.domain.GymStatisticsDaily;

/**
 * 仪表盘统计 服务层
 */
public interface IGymStatisticsDailyService {

    List<GymStatisticsDaily> selectStatisticsWithVenueName(GymStatisticsDaily stat);

    List<GymStatisticsDaily> selectStatisticsList();

    /** 实时统计：总场馆数 */
    int countTotalVenues();

    /** 实时统计：今日预约数 */
    int countTodayBookings();

    /** 实时统计：今日收入 */
    Map<String, Object> sumTodayRevenue();

    /** 实时统计：总用户数 */
    int countTotalUsers();

    /** 实时统计：场馆预约排行 */
    List<Map<String, Object>> selectVenueRanking();

    /** 实时统计：近7天每日统计 */
    List<Map<String, Object>> selectDailyStatsByVenue();

    /** 实时统计：各场馆总收入 */
    List<Map<String, Object>> selectVenueRevenue();
}
