package com.gymsys.system.service;

import com.gymsys.system.domain.GymFavorite;
import java.util.List;

/**
 * 用户场馆收藏Service接口
 */
public interface IGymFavoriteService {
    /**
     * 查询用户场馆收藏
     */
    public GymFavorite selectGymFavoriteByFavoriteId(Long favoriteId);

    /**
     * 查询用户场馆收藏列表
     */
    public List<GymFavorite> selectGymFavoriteList(GymFavorite gymFavorite);

    /**
     * 新增用户场馆收藏
     */
    public int insertGymFavorite(GymFavorite gymFavorite);

    /**
     * 取消收藏
     */
    public int cancelFavorite(Long userId, Long venueId);

    /**
     * 修改用户场馆收藏
     */
    public int updateGymFavorite(GymFavorite gymFavorite);

    /**
     * 批量删除用户场馆收藏
     */
    public int deleteGymFavoriteByFavoriteIds(Long[] favoriteIds);

    /**
     * 删除用户场馆收藏信息
     */
    public int deleteGymFavoriteByFavoriteId(Long favoriteId);

    /**
     * 查询是否收藏了某场馆
     */
    public boolean checkIsFavorited(Long userId, Long venueId);
}
