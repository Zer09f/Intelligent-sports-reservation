package com.gymsys.system.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.domain.GymBanner;
import com.gymsys.system.mapper.GymBannerMapper;
import com.gymsys.system.service.IGymBannerService;

@Service
public class GymBannerServiceImpl implements IGymBannerService {

    @Autowired
    private GymBannerMapper bannerMapper;

    @Override
    public List<GymBanner> selectBannerList(GymBanner banner) {
        return bannerMapper.selectBannerList(banner);
    }

    @Override
    public GymBanner selectBannerById(Long bannerId) {
        return bannerMapper.selectBannerById(bannerId);
    }

    @Override
    public int insertBanner(GymBanner banner) {
        return bannerMapper.insertBanner(banner);
    }

    @Override
    public int updateBanner(GymBanner banner) {
        return bannerMapper.updateBanner(banner);
    }

    @Override
    public int deleteBannerByIds(Long[] bannerIds) {
        return bannerMapper.deleteBannerByIds(bannerIds);
    }
}
