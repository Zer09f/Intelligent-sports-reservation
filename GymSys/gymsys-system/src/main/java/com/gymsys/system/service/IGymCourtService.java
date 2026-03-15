package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymCourt;

/**
 * 场地 服务层
 */
public interface IGymCourtService {
    List<GymCourt> selectCourtDetailByVenueId(Long venueId);

    List<GymCourt> selectCourtListWithDetail(GymCourt court);

    int insertCourt(GymCourt court);

    int updateCourt(GymCourt court);

    int deleteCourtByIds(Long[] courtIds);
}
