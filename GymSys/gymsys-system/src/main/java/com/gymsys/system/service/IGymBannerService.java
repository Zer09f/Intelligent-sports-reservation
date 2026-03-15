package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymBanner;

/**
 * 轮播图 服务层
 */
public interface IGymBannerService {
    List<GymBanner> selectBannerList(GymBanner banner);

    GymBanner selectBannerById(Long bannerId);

    int insertBanner(GymBanner banner);

    int updateBanner(GymBanner banner);

    int deleteBannerByIds(Long[] bannerIds);
}
