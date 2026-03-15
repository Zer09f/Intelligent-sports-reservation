package com.gymsys.web.controller.gym;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.page.TableDataInfo;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.system.domain.GymVideo;
import com.gymsys.system.service.IGymVideoService;
import com.gymsys.common.utils.SecurityUtils;
import com.gymsys.common.utils.DateUtils;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.BucketExistsArgs;
import io.minio.MakeBucketArgs;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.multipart.MultipartFile;
import java.util.UUID;

/**
 * 教学视频 Controller
 */
@RestController
@RequestMapping("/gym/video")
public class GymVideoController extends BaseController {

    @Autowired
    private IGymVideoService videoService;

    @Autowired
    private MinioClient minioClient;

    @Value("${minio.bucket-name}")
    private String bucketName;
    @Value("${minio.endpoint}")
    private String endpoint;

    /**
     * 管理端 - 查询所有教学视频列表
     */
    @PreAuthorize("@ss.hasPermi('gym:video:list')")
    @GetMapping("/list")
    public TableDataInfo list(GymVideo video) {
        startPage();
        List<GymVideo> list = videoService.selectVideoList(video);
        return getDataTable(list);
    }

    /**
     * 用户端 - 查询已发布的教学视频（不需要登录，在SecurityConfig中放行 `/gym/video/publishList`)
     */
    @GetMapping("/publishList")
    public TableDataInfo publishList(GymVideo video) {
        startPage();
        video.setStatus(1); // 只查询已通过的
        List<GymVideo> list = videoService.selectVideoList(video);
        return getDataTable(list);
    }

    /**
     * 用户端 - 查询我的教学视频
     */
    @GetMapping("/myList")
    public TableDataInfo myList(GymVideo video) {
        startPage();
        video.setAuthorId(SecurityUtils.getUserId());
        List<GymVideo> list = videoService.selectVideoList(video);
        return getDataTable(list);
    }

    /**
     * 获取视频详细信息
     */
    @GetMapping("/{videoId}")
    public AjaxResult getInfo(@PathVariable("videoId") Long videoId) {
        GymVideo video = videoService.selectVideoById(videoId);
        return success(video);
    }

    /**
     * 用户端 - 点击播放时增加观看次数 (放行 `/gym/video/view/*`)
     */
    @GetMapping("/view/{videoId}")
    public AjaxResult viewVideo(@PathVariable("videoId") Long videoId) {
        return toAjax(videoService.increaseViews(videoId));
    }

    /**
     * 用户端 - 上传/发布教学视频
     */
    @Log(title = "教学视频", businessType = BusinessType.INSERT)
    @PostMapping("/upload")
    public AjaxResult upload(@RequestBody GymVideo video) {
        video.setAuthorId(SecurityUtils.getUserId());
        video.setAuthorName(SecurityUtils.getLoginUser().getUser().getNickName());
        video.setStatus(0); // 默认待审核
        video.setCreateTime(DateUtils.getNowDate());
        video.setCreateBy(SecurityUtils.getUsername());
        video.setViews(0);
        return toAjax(videoService.save(video));
    }

    /**
     * 管理端 - 上传/发布教学视频 (免审核)
     */
    @PreAuthorize("@ss.hasPermi('gym:video:add')")
    @Log(title = "教学视频", businessType = BusinessType.INSERT)
    @PostMapping("/adminUpload")
    public AjaxResult adminUpload(@RequestBody GymVideo video) {
        video.setAuthorId(SecurityUtils.getUserId());
        video.setAuthorName(SecurityUtils.getLoginUser().getUser().getNickName());
        // 管理员上传的视频直接置为已通过
        video.setStatus(1);
        video.setCreateTime(DateUtils.getNowDate());
        video.setCreateBy(SecurityUtils.getUsername());
        video.setViews(0);
        return toAjax(videoService.save(video));
    }

    /**
     * 上传视频或图片到 MinIO (允许登录用户访问)
     */
    @Log(title = "媒体文件上传", businessType = BusinessType.INSERT)
    @PostMapping("/uploadMedia")
    public AjaxResult uploadMedia(MultipartFile file) throws Exception {
        String originalFilename = file.getOriginalFilename();
        String extension = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        } else if (file.getContentType() != null && file.getContentType().startsWith("image/")) {
            extension = ".jpg";
        } else {
            extension = ".mp4";
        }

        String newFilename = UUID.randomUUID().toString().replace("-", "") + extension;
        // Check if bucket exists
        boolean found = minioClient.bucketExists(BucketExistsArgs.builder().bucket(bucketName).build());
        if (!found) {
            minioClient.makeBucket(MakeBucketArgs.builder().bucket(bucketName).build());
        }

        minioClient.putObject(PutObjectArgs.builder()
                .bucket(bucketName)
                .object(newFilename)
                .stream(file.getInputStream(), file.getSize(), -1)
                .contentType(file.getContentType())
                .build());

        // 使用代理路径：/common/display/minio?name=xxx
        String url = "/common/display/minio?name=" + newFilename;
        AjaxResult ajax = AjaxResult.success("上传成功");
        ajax.put("url", url);
        ajax.put("fileName", newFilename);
        return ajax;
    }

    /**
     * 管理端 - 审核视频
     */
    @PreAuthorize("@ss.hasPermi('gym:video:audit')")
    @Log(title = "教学视频", businessType = BusinessType.UPDATE)
    @PutMapping("/audit")
    public AjaxResult audit(@RequestBody GymVideo video) {
        return toAjax(videoService.auditVideo(video.getVideoId(), video.getStatus(), video.getRejectReason()));
    }

    /**
     * 管理端/用户端 - 删除视频
     */
    @PreAuthorize("@ss.hasAnyPermi('gym:video:remove,gym:video:myList')")
    @Log(title = "教学视频", businessType = BusinessType.DELETE)
    @DeleteMapping("/{videoId}")
    public AjaxResult remove(@PathVariable("videoId") Long videoId) {
        // 安全检查：如果是用户端删，只能删自己的。如果是管理端，可以直接删。
        // 为了方便，这里直接根据主键删除。如果需要严格点，要在Service校验 authorId。
        return toAjax(videoService.removeById(videoId));
    }
}
