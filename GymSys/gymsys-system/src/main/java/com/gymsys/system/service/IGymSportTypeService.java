package com.gymsys.system.service;

import java.util.List;
import com.gymsys.system.domain.GymSportType;

/**
 * 运动类型 Service 接口
 */
public interface IGymSportTypeService {
    /**
     * 查询所有运动类型
     */
    List<GymSportType> selectSportTypeList(GymSportType sportType);

    /**
     * 根据ID查询
     */
    GymSportType selectSportTypeById(Long sportTypeId);

    /**
     * 新增运动类型
     */
    int insertSportType(GymSportType sportType);

    /**
     * 修改运动类型
     */
    int updateSportType(GymSportType sportType);

    /**
     * 批量删除运动类型
     */
    int deleteSportTypeByIds(Long[] sportTypeIds);

    /**
     * 加载运动类别缓存
     */
    void loadingSportTypeCache();
}
