package com.gymsys.system.mapper;

import java.util.List;
import com.gymsys.system.domain.GymVenue;
import org.apache.ibatis.annotations.Param;

/**
 * 场馆信息 数据层
 */
public interface GymVenueMapper {

    /**
     * 带聚合的场馆列表（包含场地数、最低价、平均评分）
     */
    List<GymVenue> selectVenueListWithStats(GymVenue venue);

    /**
     * 按预约次数倒序查询热门场馆
     * 
     * @param limit 限制条数
     * @return 热门场馆列表
     */
    List<GymVenue> selectHotVenuesByBookingCount(@Param("limit") Integer limit);

    /**
     * 带聚合的场馆详情
     */
    GymVenue selectVenueDetailById(@Param("venueId") Long venueId);

    /**
     * 根据场馆ID查询
     */
    GymVenue selectVenueById(Long venueId);

    /**
     * 新增场馆
     */
    int insertVenue(GymVenue venue);

    /**
     * 修改场馆
     */
    int updateVenue(GymVenue venue);

    /**
     * 删除场馆（逻辑删除）
     */
    int deleteVenueByIds(Long[] venueIds);
}
