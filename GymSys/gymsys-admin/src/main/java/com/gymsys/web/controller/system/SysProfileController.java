package com.gymsys.web.controller.system;

import java.util.Map;
import java.util.regex.Pattern;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import com.gymsys.common.annotation.Log;
import com.gymsys.common.config.RuoYiConfig;
import com.gymsys.common.core.controller.BaseController;
import com.gymsys.common.core.domain.AjaxResult;
import com.gymsys.common.core.domain.entity.SysUser;
import com.gymsys.common.core.domain.model.LoginUser;
import com.gymsys.common.enums.BusinessType;
import com.gymsys.common.utils.DateUtils;
import com.gymsys.common.utils.SecurityUtils;
import com.gymsys.common.utils.StringUtils;
import com.gymsys.common.utils.file.FileUploadUtils;
import com.gymsys.common.utils.file.FileUtils;
import com.gymsys.common.utils.file.MimeTypeUtils;
import com.gymsys.framework.web.service.TokenService;
import com.gymsys.system.service.ISysUserService;

/**
 * 个人信息 业务处理
 * 
 * @author ruoyi
 */
@RestController
@RequestMapping("/system/user/profile")
public class SysProfileController extends BaseController {
    @Autowired
    private ISysUserService userService;

    @Autowired
    private TokenService tokenService;

    /**
     * 个人信息（从数据库实时查询，确保数据最新）
     */
    @GetMapping
    public AjaxResult profile() {
        LoginUser loginUser = getLoginUser();
        // 从数据库重新查询用户信息，避免 Redis 缓存不一致
        SysUser user = userService.selectUserById(loginUser.getUserId());
        AjaxResult ajax = AjaxResult.success(user);
        ajax.put("roleGroup", userService.selectUserRoleGroup(loginUser.getUsername()));
        ajax.put("postGroup", userService.selectUserPostGroup(loginUser.getUsername()));
        return ajax;
    }

    /**
     * 修改用户个人信息
     */
    @Log(title = "个人信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult updateProfile(@RequestBody SysUser user) {
        LoginUser loginUser = getLoginUser();
        SysUser currentUser = loginUser.getUser();

        // 手机号必填且格式校验
        String phone = user.getPhonenumber();
        if (StringUtils.isEmpty(phone)) {
            return error("手机号不能为空");
        }
        if (!Pattern.matches("^1[3-9]\\d{9}$", phone)) {
            return error("手机号格式不正确，请输入 11 位中国大陆手机号");
        }

        currentUser.setNickName(user.getNickName());
        currentUser.setEmail(user.getEmail());
        currentUser.setPhonenumber(phone);
        currentUser.setSex(user.getSex());
        currentUser.setUpdateBy(loginUser.getUsername());

        if (!userService.checkPhoneUnique(currentUser)) {
            return error("修改失败，该手机号已被其他账号绑定");
        }
        if (StringUtils.isNotEmpty(user.getEmail()) && !userService.checkEmailUnique(currentUser)) {
            return error("修改失败，该邮箱已被其他账号绑定");
        }
        if (userService.updateUserProfile(currentUser) > 0) {
            // 同时更新缓存中的用户信息
            tokenService.setLoginUser(loginUser);
            return success();
        }
        return error("修改个人信息失败，请联系管理员");
    }

    /**
     * 重置密码
     */
    @Log(title = "个人信息", businessType = BusinessType.UPDATE)
    @PutMapping("/updatePwd")
    public AjaxResult updatePwd(@RequestBody Map<String, String> params) {
        String oldPassword = params.get("oldPassword");
        String newPassword = params.get("newPassword");
        LoginUser loginUser = getLoginUser();
        Long userId = loginUser.getUserId();
        SysUser user = userService.selectUserById(userId);
        String password = user.getPassword();
        if (!SecurityUtils.matchesPassword(oldPassword, password)) {
            return error("修改密码失败，旧密码错误");
        }
        if (SecurityUtils.matchesPassword(newPassword, password)) {
            return error("新密码不能与旧密码相同");
        }
        newPassword = SecurityUtils.encryptPassword(newPassword);
        if (userService.resetUserPwd(userId, newPassword) > 0) {
            // 更新缓存用户密码&密码最后更新时间
            loginUser.getUser().setPwdUpdateDate(DateUtils.getNowDate());
            loginUser.getUser().setPassword(newPassword);
            tokenService.setLoginUser(loginUser);
            return success();
        }
        return error("修改密码异常，请联系管理员");
    }

    /**
     * 头像上传
     */
    @Log(title = "用户头像", businessType = BusinessType.UPDATE)
    @PostMapping("/avatar")
    public AjaxResult avatar(@RequestParam("avatarfile") MultipartFile file) throws Exception {
        if (!file.isEmpty()) {
            LoginUser loginUser = getLoginUser();
            String avatar = FileUploadUtils.upload(RuoYiConfig.getAvatarPath(), file, MimeTypeUtils.IMAGE_EXTENSION,
                    true);
            if (userService.updateUserAvatar(loginUser.getUserId(), avatar)) {
                String oldAvatar = loginUser.getUser().getAvatar();
                if (StringUtils.isNotEmpty(oldAvatar)) {
                    FileUtils.deleteFile(RuoYiConfig.getProfile() + FileUtils.stripPrefix(oldAvatar));
                }
                AjaxResult ajax = AjaxResult.success();
                ajax.put("imgUrl", avatar);
                // 更新缓存用户头像
                loginUser.getUser().setAvatar(avatar);
                tokenService.setLoginUser(loginUser);
                return ajax;
            }
        }
        return error("上传图片异常，请联系管理员");
    }
}
