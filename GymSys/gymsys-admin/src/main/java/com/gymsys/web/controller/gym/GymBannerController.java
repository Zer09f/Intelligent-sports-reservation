package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.system.domain.GymBanner;
import com.gymsys.system.service.IGymBannerService;
import org.springframework.security.access.prepost.PreAuthorize;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.enums.BusinessType;

/**
 * 轮播图 Controller（用户端公开接口）
 */
@RestController
@RequestMapping("/gym/banner")
public class GymBannerController extends BaseController {

    @Autowired
    private IGymBannerService bannerService;

    @GetMapping("/list")
    public AjaxResult list() {
        GymBanner query = new GymBanner();
        query.setStatus("0");
        List<GymBanner> bannerList = bannerService.selectBannerList(query);
        return success(bannerList);
    }

    /**
     * 查询轮播图分页列表
     */
    @PreAuthorize("@ss.hasPermi('gym:banner:list')")
    @GetMapping("/page")
    public TableDataInfo page(GymBanner banner) {
        startPage();
        List<GymBanner> list = bannerService.selectBannerList(banner);
        return getDataTable(list);
    }

    /**
     * 获取轮播图详细信息
     */
    @PreAuthorize("@ss.hasPermi('gym:banner:query')")
    @GetMapping(value = "/{bannerId}")
    public AjaxResult getInfo(@PathVariable("bannerId") Long bannerId) {
        return success(bannerService.selectBannerById(bannerId));
    }

    /**
     * 新增轮播图
     */
    @PreAuthorize("@ss.hasPermi('gym:banner:add')")
    @Log(title = "轮播图管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody GymBanner banner) {
        banner.setCreateBy(getUsername());
        return toAjax(bannerService.insertBanner(banner));
    }

    /**
     * 修改轮播图
     */
    @PreAuthorize("@ss.hasPermi('gym:banner:edit')")
    @Log(title = "轮播图管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody GymBanner banner) {
        banner.setUpdateBy(getUsername());
        return toAjax(bannerService.updateBanner(banner));
    }

    /**
     * 删除轮播图
     */
    @PreAuthorize("@ss.hasPermi('gym:banner:remove')")
    @Log(title = "轮播图管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{bannerIds}")
    public AjaxResult remove(@PathVariable Long[] bannerIds) {
        return toAjax(bannerService.deleteBannerByIds(bannerIds));
    }
}
