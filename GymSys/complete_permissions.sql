-- ----------------------------
-- 补全“场地运营”模块的按钮权限
-- 请在数据库管理工具（如 Navicat）中执行以下脚本
-- ----------------------------

-- 1. 场地管理 (Venue Management)
SET @venue_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '场地管理' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('场地查询', @venue_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:venue:list', '#', 'admin', SYSDATE(), '场地查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('场地新增', @venue_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:venue:add', '#', 'admin', SYSDATE(), '场地新增按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('场地修改', @venue_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:venue:edit', '#', 'admin', SYSDATE(), '场地修改按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('场地删除', @venue_parent_id, '4', '#', '', 1, 0, 'F', '0', '0', 'gym:venue:remove', '#', 'admin', SYSDATE(), '场地删除按钮');

-- 2. 预约管理 (Booking Management)
SET @booking_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '预约管理' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('预约查询', @booking_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:booking:list', '#', 'admin', SYSDATE(), '预约查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('预约详情', @booking_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:booking:query', '#', 'admin', SYSDATE(), '预约详情按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('预约处理', @booking_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:booking:edit', '#', 'admin', SYSDATE(), '预约处理按钮');

-- 3. 公告管理 (Announcement Management)
SET @ann_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '公告管理' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('公告查询', @ann_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:announcement:list', '#', 'admin', SYSDATE(), '公告查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('公告新增', @ann_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:announcement:add', '#', 'admin', SYSDATE(), '公告新增按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('公告修改', @ann_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:announcement:edit', '#', 'admin', SYSDATE(), '公告修改按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('公告删除', @ann_parent_id, '4', '#', '', 1, 0, 'F', '0', '0', 'gym:announcement:remove', '#', 'admin', SYSDATE(), '公告删除按钮');

-- 4. 评价管理 (Review Management)
SET @review_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '评价管理' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('评价查询', @review_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:review:query', '#', 'admin', SYSDATE(), '评价查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('评价回复', @review_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:review:reply', '#', 'admin', SYSDATE(), '评价回复按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('评价修改', @review_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:review:edit', '#', 'admin', SYSDATE(), '评价修改按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('评价删除', @review_parent_id, '4', '#', '', 1, 0, 'F', '0', '0', 'gym:review:remove', '#', 'admin', SYSDATE(), '评价删除按钮');

-- 5. 视频审核 (Video Audit)
SET @video_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '视频审核' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('视频查询', @video_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:video:list', '#', 'admin', SYSDATE(), '视频查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('发布视频', @video_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:video:add', '#', 'admin', SYSDATE(), '发布视频按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('视频审核', @video_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:video:audit', '#', 'admin', SYSDATE(), '视频审核按钮');

-- 6. 轮播图管理 (Banner Management)
SET @banner_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '轮播图管理' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('轮播图查询', @banner_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:banner:list', '#', 'admin', SYSDATE(), '轮播图查询按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('轮播图详情', @banner_parent_id, '2', '#', '', 1, 0, 'F', '0', '0', 'gym:banner:query', '#', 'admin', SYSDATE(), '轮播图详情按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('轮播图新增', @banner_parent_id, '3', '#', '', 1, 0, 'F', '0', '0', 'gym:banner:add', '#', 'admin', SYSDATE(), '轮播图新增按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('轮播图修改', @banner_parent_id, '4', '#', '', 1, 0, 'F', '0', '0', 'gym:banner:edit', '#', 'admin', SYSDATE(), '轮播图修改按钮');
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('轮播图删除', @banner_parent_id, '5', '#', '', 1, 0, 'F', '0', '0', 'gym:banner:remove', '#', 'admin', SYSDATE(), '轮播图删除按钮');

-- 7. 首页看板 (Dashboard)
-- 通常首页看板就在“首页”或单独的统计菜单下
SET @dash_parent_id = (SELECT menu_id FROM sys_menu WHERE menu_name = '首页' LIMIT 1);
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark)
VALUES ('统计查询', @dash_parent_id, '1', '#', '', 1, 0, 'F', '0', '0', 'gym:dashboard:list', '#', 'admin', SYSDATE(), '统计查询按钮');
