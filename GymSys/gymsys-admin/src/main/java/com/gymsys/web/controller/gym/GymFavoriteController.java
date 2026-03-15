package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.system.domain.GymFavorite;
import com.gymsys.system.service.IGymFavoriteService;

/**
 * 收藏管理Controller
 */
@RestController
@RequestMapping("/gym/favorite")
public class GymFavoriteController extends BaseController {

    @Autowired
    private IGymFavoriteService gymFavoriteService;

    /**
     * 查询我的收藏列表
     */
    @GetMapping("/list")
    public TableDataInfo list(GymFavorite gymFavorite) {
        startPage();
        gymFavorite.setUserId(getUserId());
        List<GymFavorite> list = gymFavoriteService.selectGymFavoriteList(gymFavorite);
        return getDataTable(list);
    }

    /**
     * 查询是否收藏了某个场馆
     */
    @GetMapping("/check/{venueId}")
    public AjaxResult checkIsFavorited(@PathVariable Long venueId) {
        try {
            Long userId = getUserId();
            boolean isFavorited = gymFavoriteService.checkIsFavorited(userId, venueId);
            return success(isFavorited);
        } catch (Exception e) {
            // 未登录情况
            return success(false);
        }
    }

    /**
     * 新增收藏
     */
    @Log(title = "收藏管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody GymFavorite gymFavorite) {
        gymFavorite.setUserId(getUserId());
        // 查重
        if (gymFavoriteService.checkIsFavorited(getUserId(), gymFavorite.getVenueId())) {
            return success(); // 已经收藏过了
        }
        return toAjax(gymFavoriteService.insertGymFavorite(gymFavorite));
    }

    /**
     * 取消收藏
     */
    @Log(title = "收藏管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/cancel/{venueId}")
    public AjaxResult cancel(@PathVariable Long venueId) {
        return toAjax(gymFavoriteService.cancelFavorite(getUserId(), venueId));
    }

}
