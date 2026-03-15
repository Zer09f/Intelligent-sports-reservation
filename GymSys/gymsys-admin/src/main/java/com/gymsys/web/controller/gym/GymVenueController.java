package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.system.domain.GymVenue;
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.service.IGymVenueService;
import com.gymsys.system.service.IGymCourtService;
import com.gymsys.framework.websocket.WebSocketServer;

/**
 * 场馆管理 Controller
 */
@RestController
@RequestMapping("/gym/venue")
public class GymVenueController extends BaseController {

    @Autowired
    private IGymVenueService venueService;

    @Autowired
    private IGymCourtService courtService;

    /**
     * 查询场馆列表（含场地数、最低价、平均评分）
     */
    @GetMapping("/list")
    public TableDataInfo list(GymVenue venue) {
        startPage();
        List<GymVenue> list = venueService.selectVenueListWithStats(venue);
        return getDataTable(list);
    }

    /**
     * 获取场馆详情（含聚合字段 + 场地列表）
     */
    @GetMapping("/{venueId}")
    public AjaxResult getInfo(@PathVariable Long venueId) {
        GymVenue venue = venueService.selectVenueDetailById(venueId);
        List<GymCourt> courts = courtService.selectCourtDetailByVenueId(venueId);
        AjaxResult ajax = AjaxResult.success(venue);
        ajax.put("courts", courts);
        return ajax;
    }

    @PreAuthorize("@ss.hasPermi('gym:venue:add')")
    @Log(title = "场馆管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody GymVenue venue) {
        venue.setCreateBy(getUsername());
        int row = venueService.insertVenue(venue);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }

    @PreAuthorize("@ss.hasPermi('gym:venue:edit')")
    @Log(title = "场馆管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody GymVenue venue) {
        venue.setUpdateBy(getUsername());
        int row = venueService.updateVenue(venue);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }

    @PreAuthorize("@ss.hasPermi('gym:venue:remove')")
    @Log(title = "场馆管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{venueIds}")
    public AjaxResult remove(@PathVariable Long[] venueIds) {
        int row = venueService.deleteVenueByIds(venueIds);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }
}
