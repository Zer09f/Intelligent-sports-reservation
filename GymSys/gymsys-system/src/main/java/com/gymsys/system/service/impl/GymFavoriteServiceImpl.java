package com.gymsys.system.service.impl;

import java.util.List;
import com.gymsys.common.utils.DateUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.mapper.GymFavoriteMapper;
import com.gymsys.system.domain.GymFavorite;
import com.gymsys.system.service.IGymFavoriteService;

@Service
public class GymFavoriteServiceImpl implements IGymFavoriteService {

    @Autowired
    private GymFavoriteMapper gymFavoriteMapper;

    @Override
    public GymFavorite selectGymFavoriteByFavoriteId(Long favoriteId) {
        return gymFavoriteMapper.selectGymFavoriteByFavoriteId(favoriteId);
    }

    @Override
    public List<GymFavorite> selectGymFavoriteList(GymFavorite gymFavorite) {
        return gymFavoriteMapper.selectGymFavoriteList(gymFavorite);
    }

    @Override
    public int insertGymFavorite(GymFavorite gymFavorite) {
        gymFavorite.setCreateTime(DateUtils.getNowDate());
        return gymFavoriteMapper.insertGymFavorite(gymFavorite);
    }

    @Override
    public int cancelFavorite(Long userId, Long venueId) {
        GymFavorite param = new GymFavorite();
        param.setUserId(userId);
        param.setVenueId(venueId);
        return gymFavoriteMapper.deleteGymFavoriteByUserAndVenue(param);
    }

    @Override
    public int updateGymFavorite(GymFavorite gymFavorite) {
        return gymFavoriteMapper.updateGymFavorite(gymFavorite);
    }

    @Override
    public int deleteGymFavoriteByFavoriteIds(Long[] favoriteIds) {
        return gymFavoriteMapper.deleteGymFavoriteByFavoriteIds(favoriteIds);
    }

    @Override
    public int deleteGymFavoriteByFavoriteId(Long favoriteId) {
        return gymFavoriteMapper.deleteGymFavoriteByFavoriteId(favoriteId);
    }

    @Override
    public boolean checkIsFavorited(Long userId, Long venueId) {
        if (userId == null || venueId == null) {
            return false;
        }
        GymFavorite param = new GymFavorite();
        param.setUserId(userId);
        param.setVenueId(venueId);
        GymFavorite result = gymFavoriteMapper.checkUserFavorite(param);
        return result != null;
    }
}
