package com.gymsys.system.mapper;

import java.util.List;
import com.gymsys.system.domain.GymBanner;

/**
 * 轮播图 数据层
 */
public interface GymBannerMapper {

    /**
     * 查询启用的轮播图列表（按排序）
     */
    List<GymBanner> selectBannerList(GymBanner banner);

    /**
     * 查询轮播图详细
     */
    GymBanner selectBannerById(Long bannerId);

    /**
     * 新增轮播图
     */
    int insertBanner(GymBanner banner);

    /**
     * 修改轮播图
     */
    int updateBanner(GymBanner banner);

    /**
     * 批量删除轮播图
     */
    int deleteBannerByIds(Long[] bannerIds);
}
