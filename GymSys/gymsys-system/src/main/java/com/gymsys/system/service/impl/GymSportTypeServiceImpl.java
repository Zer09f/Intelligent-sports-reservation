package com.gymsys.system.service.impl;

import com.gymsys.common.constant.CacheConstants;
import com.gymsys.common.core.redis.RedisCache;
import com.gymsys.common.utils.StringUtils;
import jakarta.annotation.PostConstruct;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.gymsys.system.domain.GymSportType;
import com.gymsys.system.mapper.GymSportTypeMapper;
import com.gymsys.system.service.IGymSportTypeService;

/**
 * 运动类型 Service 实现类
 */
@Service
public class GymSportTypeServiceImpl implements IGymSportTypeService {

    @Autowired
    private GymSportTypeMapper sportTypeMapper;

    @Autowired
    private RedisCache redisCache;

    /**
     * 项目启动时，初始化参数到缓存
     */
    @PostConstruct
    public void init() {
        loadingSportTypeCache();
    }

    @Override
    public List<GymSportType> selectSportTypeList(GymSportType sportType) {
        // 仅对无搜索条件的全量查询开启全列表缓存，以降低复杂度并保证首页性能
        boolean useCache = StringUtils.isEmpty(sportType.getTypeName()) && StringUtils.isEmpty(sportType.getStatus());
        String cacheKey = CacheConstants.GYM_SPORT_TYPE_KEY + "all";

        if (useCache) {
            List<GymSportType> cacheList = redisCache.getCacheObject(cacheKey);
            if (StringUtils.isNotNull(cacheList) && !cacheList.isEmpty()) {
                return cacheList;
            }
        }

        List<GymSportType> list = sportTypeMapper.selectSportTypeList(sportType);

        if (useCache && StringUtils.isNotNull(list) && !list.isEmpty()) {
            redisCache.setCacheObject(cacheKey, list);
        }
        return list;
    }

    @Override
    public GymSportType selectSportTypeById(Long sportTypeId) {
        return sportTypeMapper.selectSportTypeById(sportTypeId);
    }

    @Override
    public int insertSportType(GymSportType sportType) {
        int row = sportTypeMapper.insertSportType(sportType);
        if (row > 0) {
            loadingSportTypeCache();
        }
        return row;
    }

    @Override
    public int updateSportType(GymSportType sportType) {
        int row = sportTypeMapper.updateSportType(sportType);
        if (row > 0) {
            loadingSportTypeCache();
        }
        return row;
    }

    @Override
    public int deleteSportTypeByIds(Long[] sportTypeIds) {
        int row = sportTypeMapper.deleteSportTypeByIds(sportTypeIds);
        if (row > 0) {
            loadingSportTypeCache();
        }
        return row;
    }

    /**
     * 加载运动类别缓存
     */
    public void loadingSportTypeCache() {
        // 先删除旧缓存（防止从 List 切换到 Object 导致的冲突或残留）
        redisCache.deleteObject(CacheConstants.GYM_SPORT_TYPE_KEY + "all");
        List<GymSportType> list = sportTypeMapper.selectSportTypeList(new GymSportType());
        if (StringUtils.isNotNull(list) && !list.isEmpty()) {
            redisCache.setCacheObject(CacheConstants.GYM_SPORT_TYPE_KEY + "all", list);
        }
    }
}
