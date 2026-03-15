package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymVenue;

/**
 * 场馆 服务层
 */
public interface IGymVenueService {
    List<GymVenue> selectVenueListWithStats(GymVenue venue);

    /**
     * 按预约次数倒序查询热门场馆
     * 
     * @param limit 限制查询的条数
     * @return 热门场馆列表
     */
    List<GymVenue> selectHotVenuesByBookingCount(Integer limit);

    GymVenue selectVenueDetailById(Long venueId);

    int insertVenue(GymVenue venue);

    int updateVenue(GymVenue venue);

    int deleteVenueByIds(Long[] venueIds);
}
