package com.gymsys.system.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.mapper.GymCourtMapper;
import com.gymsys.system.service.IGymCourtService;

@Service
public class GymCourtServiceImpl implements IGymCourtService {

    @Autowired
    private GymCourtMapper courtMapper;

    @Override
    public List<GymCourt> selectCourtDetailByVenueId(Long venueId) {
        return courtMapper.selectCourtDetailByVenueId(venueId);
    }

    @Override
    public List<GymCourt> selectCourtListWithDetail(GymCourt court) {
        return courtMapper.selectCourtListWithDetail(court);
    }

    @Override
    public int insertCourt(GymCourt court) {
        return courtMapper.insertCourt(court);
    }

    @Override
    public int updateCourt(GymCourt court) {
        return courtMapper.updateCourt(court);
    }

    @Override
    public int deleteCourtByIds(Long[] courtIds) {
        return courtMapper.deleteCourtByIds(courtIds);
    }
}
