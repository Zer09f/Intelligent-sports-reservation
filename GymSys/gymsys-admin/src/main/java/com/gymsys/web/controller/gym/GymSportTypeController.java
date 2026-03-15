package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.system.domain.GymSportType;
import com.gymsys.system.service.IGymSportTypeService;

/**
 * 运动类型 Controller
 */
@RestController
@RequestMapping("/gym/sportType")
public class GymSportTypeController extends BaseController {

    @Autowired
    private IGymSportTypeService sportTypeService;

    /**
     * 查询所有运动类型列表
     */
    @GetMapping("/list")
    public AjaxResult list(GymSportType sportType) {
        List<GymSportType> list = sportTypeService.selectSportTypeList(sportType);
        return AjaxResult.success(list);
    }
}
