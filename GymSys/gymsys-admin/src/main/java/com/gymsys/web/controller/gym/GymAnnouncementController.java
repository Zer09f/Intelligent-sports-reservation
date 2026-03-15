package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.system.domain.SysNotice;
import com.gymsys.system.service.ISysNoticeService;
import com.gymsys.framework.websocket.WebSocketServer;

/**
 * 公告 Controller（用户端公开接口）
 */
@RestController
@RequestMapping("/gym/announcement")
public class GymAnnouncementController extends BaseController {

    @Autowired
    private ISysNoticeService noticeService;

    /**
     * 查询公告列表
     */
    @GetMapping("/list")
    public TableDataInfo list(SysNotice notice) {
        startPage();
        List<SysNotice> list = noticeService.selectNoticeList(notice);
        return getDataTable(list);
    }

    /**
     * 获取公告详细信息
     */
    @GetMapping(value = "/{noticeId}")
    public AjaxResult getInfo(@PathVariable("noticeId") Long noticeId) {
        return AjaxResult.success(noticeService.selectNoticeById(noticeId));
    }

    /**
     * 新增公告
     */
    @PostMapping
    public AjaxResult add(@RequestBody SysNotice notice) {
        notice.setCreateBy(getUsername());
        int row = noticeService.insertNotice(notice);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_notice");
        }
        return toAjax(row);
    }

    /**
     * 修改公告
     */
    @PutMapping
    public AjaxResult edit(@RequestBody SysNotice notice) {
        notice.setUpdateBy(getUsername());
        int row = noticeService.updateNotice(notice);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_notice");
        }
        return toAjax(row);
    }

    /**
     * 删除公告
     */
    @DeleteMapping("/{noticeIds}")
    public AjaxResult remove(@PathVariable Long[] noticeIds) {
        int row = noticeService.deleteNoticeByIds(noticeIds);
        if (row > 0) {
            WebSocketServer.sendInfo("refresh_notice");
        }
        return toAjax(row);
    }
}
