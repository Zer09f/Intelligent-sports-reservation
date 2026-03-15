package com.gymsys.system.mapper;

import java.util.List;
import com.gymsys.system.domain.GymCourt;
import org.apache.ibatis.annotations.Param;

/**
 * 场地信息 数据层
 */
public interface GymCourtMapper {

    /**
     * 查询场地列表（关联场馆名称、运动类型名称）
     */
    List<GymCourt> selectCourtListWithDetail(GymCourt court);

    /**
     * 按场馆ID查询场地（含关联信息）
     */
    List<GymCourt> selectCourtDetailByVenueId(@Param("venueId") Long venueId);

    /**
     * 根据场地ID查询
     */
    GymCourt selectCourtById(Long courtId);

    /**
     * 新增场地
     */
    int insertCourt(GymCourt court);

    /**
     * 修改场地
     */
    int updateCourt(GymCourt court);

    /**
     * 批量删除场地（逻辑删除）
     */
    int deleteCourtByIds(@Param("courtIds") Long[] courtIds);
}
