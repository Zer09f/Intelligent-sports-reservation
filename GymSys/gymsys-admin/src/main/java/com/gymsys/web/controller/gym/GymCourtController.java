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
import com.gymsys.system.domain.GymCourt;
import com.gymsys.system.service.IGymCourtService;
import com.gymsys.framework.websocket.WebSocketServer;

/**
 * 场地管理 Controller
 */
@RestController
@RequestMapping("/gym/court")
public class GymCourtController extends BaseController {

    @Autowired
    private IGymCourtService courtService;

    /**
     * 查询场地列表（含关联信息）
     */
    @PreAuthorize("@ss.hasPermi('gym:court:list')")
    @GetMapping("/list")
    public TableDataInfo list(GymCourt court) {
        startPage();
        List<GymCourt> list = courtService.selectCourtListWithDetail(court);
        return getDataTable(list);
    }

    /**
     * 新增场地
     */
    @PreAuthorize("@ss.hasPermi('gym:court:add')")
    @Log(title = "场地管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody GymCourt court) {
        court.setCreateBy(getUsername());
        if (court.getStatus() == null || court.getStatus().isEmpty()) {
            court.setStatus("0"); // 默认正常
        }
        int row = courtService.insertCourt(court);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }

    /**
     * 修改场地
     */
    @PreAuthorize("@ss.hasPermi('gym:court:edit')")
    @Log(title = "场地管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody GymCourt court) {
        int row = courtService.updateCourt(court);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }

    /**
     * 删除场地
     */
    @PreAuthorize("@ss.hasPermi('gym:court:remove')")
    @Log(title = "场地管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{courtIds}")
    public AjaxResult remove(@PathVariable Long[] courtIds) {
        int row = courtService.deleteCourtByIds(courtIds);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_venue");
        }
        return toAjax(row);
    }
}
