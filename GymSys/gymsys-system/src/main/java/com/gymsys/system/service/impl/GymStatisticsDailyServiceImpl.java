package com.gymsys.system.service.impl;

import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.domain.GymStatisticsDaily;
import com.gymsys.system.mapper.GymStatisticsDailyMapper;
import com.gymsys.system.service.IGymStatisticsDailyService;

@Service
public class GymStatisticsDailyServiceImpl implements IGymStatisticsDailyService {

        @Autowired
        private GymStatisticsDailyMapper statisticsMapper;

        @Override
        public List<GymStatisticsDaily> selectStatisticsWithVenueName(GymStatisticsDaily stat) {
                return statisticsMapper.selectStatisticsWithVenueName(stat);
        }

        @Override
        public List<GymStatisticsDaily> selectStatisticsList() {
                return statisticsMapper.selectStatisticsList();
        }

        @Override
        public int countTotalVenues() {
                return statisticsMapper.countTotalVenues();
        }

        @Override
        public int countTodayBookings() {
                return statisticsMapper.countTodayBookings();
        }

        @Override
        public Map<String, Object> sumTodayRevenue() {
                return statisticsMapper.sumTodayRevenue();
        }

        @Override
        public int countTotalUsers() {
                return statisticsMapper.countTotalUsers();
        }

        @Override
        public List<Map<String, Object>> selectVenueRanking() {
                return statisticsMapper.selectVenueRanking();
        }

        @Override
        public List<Map<String, Object>> selectDailyStatsByVenue() {
                return statisticsMapper.selectDailyStatsByVenue();
        }

        @Override
        public List<Map<String, Object>> selectVenueRevenue() {
                return statisticsMapper.selectVenueRevenue();
        }
}
