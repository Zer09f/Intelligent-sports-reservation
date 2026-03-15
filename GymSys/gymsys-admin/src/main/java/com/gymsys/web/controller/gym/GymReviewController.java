package com.gymsys.web.controller.gym;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import com.gymsys.common.annotation.Log;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.system.domain.GymReview;
import com.gymsys.system.service.IGymReviewService;

/**
 * 评价管理Controller
 */
@RestController
@RequestMapping("/gym/review")
public class GymReviewController extends BaseController {

    @Autowired
    private IGymReviewService reviewService;

    /**
     * 查询评价列表（公开接口，用户端场馆详情页查看评价）
     */
    @GetMapping("/list")
    public TableDataInfo list(GymReview review) {
        startPage();
        List<GymReview> list = reviewService.selectReviewList(review);
        return getDataTable(list);
    }

    /**
     * 获取评价详细信息
     */
    @PreAuthorize("@ss.hasPermi('gym:review:query')")
    @GetMapping(value = "/{reviewId}")
    public AjaxResult getInfo(@PathVariable("reviewId") Long reviewId) {
        return success(reviewService.selectReviewById(reviewId));
    }

    /**
     * 回复评价
     */
    @PreAuthorize("@ss.hasPermi('gym:review:reply')")
    @Log(title = "评价管理", businessType = BusinessType.UPDATE)
    @PutMapping("/reply")
    public AjaxResult reply(@RequestBody GymReview review) {
        return toAjax(reviewService.replyReview(review.getReviewId(), review.getReply()));
    }

    /**
     * 状态修改 (隐藏/显示)
     */
    @PreAuthorize("@ss.hasPermi('gym:review:edit')")
    @Log(title = "评价管理", businessType = BusinessType.UPDATE)
    @PutMapping("/changeStatus")
    public AjaxResult changeStatus(@RequestBody GymReview review) {
        return toAjax(reviewService.changeStatus(review.getReviewId(), review.getStatus()));
    }

    /**
     * 删除评价
     */
    @PreAuthorize("@ss.hasPermi('gym:review:remove')")
    @Log(title = "评价管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{reviewIds}")
    public AjaxResult remove(@PathVariable Long[] reviewIds) {
        return toAjax(reviewService.deleteReviewByIds(reviewIds));
    }
}
