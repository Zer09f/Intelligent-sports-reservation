package com.gymsys.system.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.gymsys.system.domain.GymVenue;
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.mapper.GymVenueMapper;
import com.gymsys.system.mapper.GymCourtMapper;
import com.gymsys.system.service.IGymVenueService;

@Service
public class GymVenueServiceImpl implements IGymVenueService {

    @Autowired
    private GymVenueMapper venueMapper;

    @Autowired
    private GymCourtMapper courtMapper;

    @Override
    public List<GymVenue> selectVenueListWithStats(GymVenue venue) {
        return venueMapper.selectVenueListWithStats(venue);
    }

    @Override
    public List<GymVenue> selectHotVenuesByBookingCount(Integer limit) {
        return venueMapper.selectHotVenuesByBookingCount(limit);
    }

    @Override
    public GymVenue selectVenueDetailById(Long venueId) {
        return venueMapper.selectVenueDetailById(venueId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int insertVenue(GymVenue venue) {
        int rows = venueMapper.insertVenue(venue);
        if (rows > 0) {
            if (Integer.valueOf(2).equals(venue.getVenueType())) {
                // 独立场地（venueType=2）：自动创建一条默认场地
                GymCourt defaultCourt = new GymCourt();
                defaultCourt.setVenueId(venue.getVenueId());
                defaultCourt.setCourtName(venue.getVenueName());
                defaultCourt.setCourtNumber("1");
                defaultCourt.setPriceDefault(venue.getPriceDefault());
                defaultCourt.setSportTypeId(venue.getSportTypeId());
                defaultCourt.setStatus("0");
                defaultCourt.setSortOrder(1);
                defaultCourt.setCreateBy(venue.getCreateBy());
                courtMapper.insertCourt(defaultCourt);
            } else if (Integer.valueOf(1).equals(venue.getVenueType())
                    && venue.getCourts() != null && !venue.getCourts().isEmpty()) {
                // 综合场馆（venueType=1）：批量创建前端传入的场地
                int order = 1;
                for (GymCourt court : venue.getCourts()) {
                    court.setVenueId(venue.getVenueId());
                    court.setSportTypeId(venue.getSportTypeId());
                    court.setCreateBy(venue.getCreateBy());
                    if (court.getStatus() == null || court.getStatus().isEmpty()) {
                        court.setStatus("0");
                    }
                    court.setSortOrder(order++);
                    courtMapper.insertCourt(court);
                }
            }
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateVenue(GymVenue venue) {
        int rows = venueMapper.updateVenue(venue);
        // 如果是独立场馆且传了 priceDefault，同步更新其对应的唯一场地价格
        if (Integer.valueOf(2).equals(venue.getVenueType()) && venue.getPriceDefault() != null) {
            List<GymCourt> courts = courtMapper.selectCourtDetailByVenueId(venue.getVenueId());
            if (courts != null && !courts.isEmpty()) {
                GymCourt court = courts.get(0);
                court.setPriceDefault(venue.getPriceDefault());
                courtMapper.updateCourt(court);
            }
        }
        // 如果携带了场地列表，批量更新场地价格等信息 (通常用于综合场馆)
        if (venue.getCourts() != null && !venue.getCourts().isEmpty()) {
            for (GymCourt court : venue.getCourts()) {
                if (court.getCourtId() != null) {
                    // 同步设置场馆当前的运动类型
                    court.setSportTypeId(venue.getSportTypeId());
                    courtMapper.updateCourt(court);
                }
            }
        }

        // 统一同步全量场地的运动类型 (防止未在列表中的场地类别过时)
        if (venue.getSportTypeId() != null) {
            List<GymCourt> allCourts = courtMapper.selectCourtDetailByVenueId(venue.getVenueId());
            if (allCourts != null) {
                for (GymCourt court : allCourts) {
                    if (!venue.getSportTypeId().equals(court.getSportTypeId())) {
                        court.setSportTypeId(venue.getSportTypeId());
                        courtMapper.updateCourt(court);
                    }
                }
            }
        }
        return rows;
    }

    @Override
    public int deleteVenueByIds(Long[] venueIds) {
        return venueMapper.deleteVenueByIds(venueIds);
    }
}
