package com.gymsys.system.mapper;

import com.gymsys.system.domain.GymFavorite;
import java.util.List;

/**
 * 用户场馆收藏Mapper接口
 */
public interface GymFavoriteMapper {
    /**
     * 查询用户场馆收藏
     * 
     * @param favoriteId 用户场馆收藏主键
     * @return 用户场馆收藏
     */
    public GymFavorite selectGymFavoriteByFavoriteId(Long favoriteId);

    /**
     * 查询用户场馆收藏列表
     * 
     * @param gymFavorite 用户场馆收藏
     * @return 用户场馆收藏集合
     */
    public List<GymFavorite> selectGymFavoriteList(GymFavorite gymFavorite);

    /**
     * 新增用户场馆收藏
     * 
     * @param gymFavorite 用户场馆收藏
     * @return 结果
     */
    public int insertGymFavorite(GymFavorite gymFavorite);

    /**
     * 修改用户场馆收藏
     * 
     * @param gymFavorite 用户场馆收藏
     * @return 结果
     */
    public int updateGymFavorite(GymFavorite gymFavorite);

    /**
     * 删除用户场馆收藏
     * 
     * @param favoriteId 用户场馆收藏主键
     * @return 结果
     */
    public int deleteGymFavoriteByFavoriteId(Long favoriteId);

    /**
     * 取消收藏 (根据userId和venueId)
     */
    public int deleteGymFavoriteByUserAndVenue(GymFavorite gymFavorite);

    /**
     * 批量删除用户场馆收藏
     * 
     * @param favoriteIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteGymFavoriteByFavoriteIds(Long[] favoriteIds);

    /**
     * 查询用户是否收藏了某个场馆
     */
    public GymFavorite checkUserFavorite(GymFavorite gymFavorite);
}
