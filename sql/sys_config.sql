/*
 Navicat Premium Dump SQL

 Source Server         : localhost_3306
 Source Server Type    : MySQL
 Source Server Version : 80200 (8.2.0)
 Source Host           : localhost:3306
 Source Schema         : gym_management

 Target Server Type    : MySQL
 Target Server Version : 80200 (8.2.0)
 File Encoding         : 65001

 Date: 15/03/2026 16:49:48
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for sys_config
-- ----------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config`  (
  `config_id` int NOT NULL AUTO_INCREMENT COMMENT '参数主键',
  `config_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数名称',
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数键名',
  `config_value` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '参数键值',
  `config_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'N' COMMENT '系统内置（Y是 N否）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`config_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 101 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '参数配置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_config
-- ----------------------------
INSERT INTO `sys_config` VALUES (1, '主框架页-默认皮肤样式名称', 'sys.index.skinName', 'skin-blue', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '蓝色 skin-blue、绿色 skin-green、紫色 skin-purple、红色 skin-red、黄色 skin-yellow');
INSERT INTO `sys_config` VALUES (2, '用户管理-账号初始密码', 'sys.user.initPassword', '123456', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '初始化密码 123456');
INSERT INTO `sys_config` VALUES (3, '主框架页-侧边栏主题', 'sys.index.sideTheme', 'theme-dark', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '深色主题theme-dark，浅色主题theme-light');
INSERT INTO `sys_config` VALUES (4, '账号自助-验证码开关', 'sys.account.captchaEnabled', 'true', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '是否开启验证码功能（true开启，false关闭）');
INSERT INTO `sys_config` VALUES (5, '账号自助-是否开启用户注册功能', 'sys.account.registerUser', 'true', 'Y', 'admin', '2026-02-14 16:15:37', 'admin', '2026-02-23 10:58:06', '是否开启注册用户功能（true开启，false关闭）');
INSERT INTO `sys_config` VALUES (6, '用户登录-黑名单列表', 'sys.login.blackIPList', '', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '设置登录IP黑名单限制，多个匹配项以;分隔，支持匹配（*通配、网段）');
INSERT INTO `sys_config` VALUES (7, '用户管理-初始密码修改策略', 'sys.account.initPasswordModify', '1', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '0：初始密码修改策略关闭，没有任何提示，1：提醒用户，如果未修改初始密码，则在登录时就会提醒修改密码对话框');
INSERT INTO `sys_config` VALUES (8, '用户管理-账号密码更新周期', 'sys.account.passwordValidateDays', '0', 'Y', 'admin', '2026-02-14 16:15:37', '', NULL, '密码更新周期（填写数字，数据初始化值为0不限制，若修改必须为大于0小于365的正整数），如果超过这个周期登录系统时，则在登录时就会提醒修改密码对话框');
INSERT INTO `sys_config` VALUES (100, '预约核销严格模式开关', 'gym.booking.strict_verify', 'true', 'Y', 'admin', '2026-03-15 15:16:39', 'boss', '2026-03-15 15:19:43', '是否开启核销时间窗口限制（前后30分钟）');

-- ----------------------------
-- Table structure for sys_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_dept`;
CREATE TABLE `sys_dept`  (
  `dept_id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门id',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父部门id',
  `ancestors` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '祖级列表',
  `dept_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '部门名称',
  `order_num` int NULL DEFAULT 0 COMMENT '显示顺序',
  `leader` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '负责人',
  `phone` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮箱',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '部门状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`dept_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 200 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '部门表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_dept
-- ----------------------------
INSERT INTO `sys_dept` VALUES (100, 0, '0', '若依科技', 0, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (101, 100, '0,100', '深圳总公司', 1, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (102, 100, '0,100', '长沙分公司', 2, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (103, 101, '0,100,101', '研发部门', 1, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (104, 101, '0,100,101', '市场部门', 2, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (105, 101, '0,100,101', '测试部门', 3, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (106, 101, '0,100,101', '财务部门', 4, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (107, 101, '0,100,101', '运维部门', 5, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (108, 102, '0,100,102', '市场部门', 1, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);
INSERT INTO `sys_dept` VALUES (109, 102, '0,100,102', '财务部门', 2, '若依', '15888888888', 'ry@qq.com', '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL);

-- ----------------------------
-- Table structure for sys_dict_data
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_data`;
CREATE TABLE `sys_dict_data`  (
  `dict_code` bigint NOT NULL AUTO_INCREMENT COMMENT '字典编码',
  `dict_sort` int NULL DEFAULT 0 COMMENT '字典排序',
  `dict_label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典标签',
  `dict_value` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典键值',
  `dict_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典类型',
  `css_class` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '样式属性（其他样式扩展）',
  `list_class` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '表格回显样式',
  `is_default` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'N' COMMENT '是否默认（Y是 N否）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_code`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '字典数据表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_dict_data
-- ----------------------------
INSERT INTO `sys_dict_data` VALUES (1, 1, '男', '0', 'sys_user_sex', '', '', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '性别男');
INSERT INTO `sys_dict_data` VALUES (2, 2, '女', '1', 'sys_user_sex', '', '', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '性别女');
INSERT INTO `sys_dict_data` VALUES (3, 3, '未知', '2', 'sys_user_sex', '', '', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '性别未知');
INSERT INTO `sys_dict_data` VALUES (4, 1, '显示', '0', 'sys_show_hide', '', 'primary', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '显示菜单');
INSERT INTO `sys_dict_data` VALUES (5, 2, '隐藏', '1', 'sys_show_hide', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '隐藏菜单');
INSERT INTO `sys_dict_data` VALUES (6, 1, '正常', '0', 'sys_normal_disable', '', 'primary', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '正常状态');
INSERT INTO `sys_dict_data` VALUES (7, 2, '停用', '1', 'sys_normal_disable', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '停用状态');
INSERT INTO `sys_dict_data` VALUES (8, 1, '正常', '0', 'sys_job_status', '', 'primary', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '正常状态');
INSERT INTO `sys_dict_data` VALUES (9, 2, '暂停', '1', 'sys_job_status', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '停用状态');
INSERT INTO `sys_dict_data` VALUES (10, 1, '默认', 'DEFAULT', 'sys_job_group', '', '', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '默认分组');
INSERT INTO `sys_dict_data` VALUES (11, 2, '系统', 'SYSTEM', 'sys_job_group', '', '', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '系统分组');
INSERT INTO `sys_dict_data` VALUES (12, 1, '是', 'Y', 'sys_yes_no', '', 'primary', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '系统默认是');
INSERT INTO `sys_dict_data` VALUES (13, 2, '否', 'N', 'sys_yes_no', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '系统默认否');
INSERT INTO `sys_dict_data` VALUES (14, 1, '通知', '1', 'sys_notice_type', '', 'warning', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '通知');
INSERT INTO `sys_dict_data` VALUES (15, 2, '公告', '2', 'sys_notice_type', '', 'success', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '公告');
INSERT INTO `sys_dict_data` VALUES (16, 1, '正常', '0', 'sys_notice_status', '', 'primary', 'Y', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '正常状态');
INSERT INTO `sys_dict_data` VALUES (17, 2, '关闭', '1', 'sys_notice_status', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '关闭状态');
INSERT INTO `sys_dict_data` VALUES (18, 99, '其他', '0', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '其他操作');
INSERT INTO `sys_dict_data` VALUES (19, 1, '新增', '1', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '新增操作');
INSERT INTO `sys_dict_data` VALUES (20, 2, '修改', '2', 'sys_oper_type', '', 'info', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '修改操作');
INSERT INTO `sys_dict_data` VALUES (21, 3, '删除', '3', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '删除操作');
INSERT INTO `sys_dict_data` VALUES (22, 4, '授权', '4', 'sys_oper_type', '', 'primary', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '授权操作');
INSERT INTO `sys_dict_data` VALUES (23, 5, '导出', '5', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '导出操作');
INSERT INTO `sys_dict_data` VALUES (24, 6, '导入', '6', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '导入操作');
INSERT INTO `sys_dict_data` VALUES (25, 7, '强退', '7', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '强退操作');
INSERT INTO `sys_dict_data` VALUES (26, 8, '生成代码', '8', 'sys_oper_type', '', 'warning', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '生成操作');
INSERT INTO `sys_dict_data` VALUES (27, 9, '清空数据', '9', 'sys_oper_type', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '清空操作');
INSERT INTO `sys_dict_data` VALUES (28, 1, '成功', '0', 'sys_common_status', '', 'primary', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '正常状态');
INSERT INTO `sys_dict_data` VALUES (29, 2, '失败', '1', 'sys_common_status', '', 'danger', 'N', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '停用状态');

-- ----------------------------
-- Table structure for sys_dict_type
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_type`;
CREATE TABLE `sys_dict_type`  (
  `dict_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典主键',
  `dict_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典名称',
  `dict_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '字典类型',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_id`) USING BTREE,
  UNIQUE INDEX `dict_type`(`dict_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '字典类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_dict_type
-- ----------------------------
INSERT INTO `sys_dict_type` VALUES (1, '用户性别', 'sys_user_sex', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '用户性别列表');
INSERT INTO `sys_dict_type` VALUES (2, '菜单状态', 'sys_show_hide', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '菜单状态列表');
INSERT INTO `sys_dict_type` VALUES (3, '系统开关', 'sys_normal_disable', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '系统开关列表');
INSERT INTO `sys_dict_type` VALUES (4, '任务状态', 'sys_job_status', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '任务状态列表');
INSERT INTO `sys_dict_type` VALUES (5, '任务分组', 'sys_job_group', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '任务分组列表');
INSERT INTO `sys_dict_type` VALUES (6, '系统是否', 'sys_yes_no', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '系统是否列表');
INSERT INTO `sys_dict_type` VALUES (7, '通知类型', 'sys_notice_type', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '通知类型列表');
INSERT INTO `sys_dict_type` VALUES (8, '通知状态', 'sys_notice_status', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '通知状态列表');
INSERT INTO `sys_dict_type` VALUES (9, '操作类型', 'sys_oper_type', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '操作类型列表');
INSERT INTO `sys_dict_type` VALUES (10, '系统状态', 'sys_common_status', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '登录状态列表');

-- ----------------------------
-- Table structure for sys_job
-- ----------------------------
DROP TABLE IF EXISTS `sys_job`;
CREATE TABLE `sys_job`  (
  `job_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `job_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '任务名称',
  `job_group` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'DEFAULT' COMMENT '任务组名',
  `invoke_target` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调用目标字符串',
  `cron_expression` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT 'cron执行表达式',
  `misfire_policy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '3' COMMENT '计划执行错误策略（1立即执行 2执行一次 3放弃执行）',
  `concurrent` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '是否并发执行（0允许 1禁止）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '状态（0正常 1暂停）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '备注信息',
  PRIMARY KEY (`job_id`, `job_name`, `job_group`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '定时任务调度表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_job
-- ----------------------------
INSERT INTO `sys_job` VALUES (1, '系统默认（无参）', 'DEFAULT', 'ryTask.ryNoParams', '0/10 * * * * ?', '3', '1', '1', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_job` VALUES (2, '系统默认（有参）', 'DEFAULT', 'ryTask.ryParams(\'ry\')', '0/15 * * * * ?', '3', '1', '1', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_job` VALUES (3, '系统默认（多参）', 'DEFAULT', 'ryTask.ryMultipleParams(\'ry\', true, 2000L, 316.50D, 100)', '0/20 * * * * ?', '3', '1', '1', 'admin', '2026-02-14 16:15:37', '', NULL, '');

-- ----------------------------
-- Table structure for sys_job_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_job_log`;
CREATE TABLE `sys_job_log`  (
  `job_log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务日志ID',
  `job_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务组名',
  `invoke_target` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调用目标字符串',
  `job_message` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日志信息',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '执行状态（0正常 1失败）',
  `exception_info` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '异常信息',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`job_log_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '定时任务调度日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_job_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_logininfor
-- ----------------------------
DROP TABLE IF EXISTS `sys_logininfor`;
CREATE TABLE `sys_logininfor`  (
  `info_id` bigint NOT NULL AUTO_INCREMENT COMMENT '访问ID',
  `user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '用户账号',
  `ipaddr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '登录IP地址',
  `login_location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '登录地点',
  `browser` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '浏览器类型',
  `os` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作系统',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '登录状态（0成功 1失败）',
  `msg` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '提示消息',
  `login_time` datetime NULL DEFAULT NULL COMMENT '访问时间',
  PRIMARY KEY (`info_id`) USING BTREE,
  INDEX `idx_sys_logininfor_s`(`status` ASC) USING BTREE,
  INDEX `idx_sys_logininfor_lt`(`login_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 235 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统访问记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_logininfor
-- ----------------------------
INSERT INTO `sys_logininfor` VALUES (100, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-14 17:01:21');
INSERT INTO `sys_logininfor` VALUES (101, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-16 18:11:14');
INSERT INTO `sys_logininfor` VALUES (102, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-16 18:18:14');
INSERT INTO `sys_logininfor` VALUES (103, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-16 18:34:09');
INSERT INTO `sys_logininfor` VALUES (104, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-16 18:35:34');
INSERT INTO `sys_logininfor` VALUES (105, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-16 18:36:20');
INSERT INTO `sys_logininfor` VALUES (106, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-16 18:40:28');
INSERT INTO `sys_logininfor` VALUES (107, 'user', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-17 12:37:41');
INSERT INTO `sys_logininfor` VALUES (108, 'usertest', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-17 12:37:49');
INSERT INTO `sys_logininfor` VALUES (109, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-17 12:37:56');
INSERT INTO `sys_logininfor` VALUES (110, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-17 12:38:10');
INSERT INTO `sys_logininfor` VALUES (111, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-17 12:39:37');
INSERT INTO `sys_logininfor` VALUES (112, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-17 12:39:46');
INSERT INTO `sys_logininfor` VALUES (113, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-17 12:40:25');
INSERT INTO `sys_logininfor` VALUES (114, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-17 12:48:00');
INSERT INTO `sys_logininfor` VALUES (115, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-17 12:48:09');
INSERT INTO `sys_logininfor` VALUES (116, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-17 19:54:28');
INSERT INTO `sys_logininfor` VALUES (117, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-21 18:46:41');
INSERT INTO `sys_logininfor` VALUES (118, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-23 10:36:21');
INSERT INTO `sys_logininfor` VALUES (119, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 10:36:42');
INSERT INTO `sys_logininfor` VALUES (120, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-23 10:40:54');
INSERT INTO `sys_logininfor` VALUES (121, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 10:53:01');
INSERT INTO `sys_logininfor` VALUES (122, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-23 10:58:12');
INSERT INTO `sys_logininfor` VALUES (123, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '注册成功', '2026-02-23 11:00:37');
INSERT INTO `sys_logininfor` VALUES (124, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码已失效', '2026-02-23 11:21:57');
INSERT INTO `sys_logininfor` VALUES (125, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码错误', '2026-02-23 11:22:00');
INSERT INTO `sys_logininfor` VALUES (126, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码错误', '2026-02-23 11:22:02');
INSERT INTO `sys_logininfor` VALUES (127, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 11:22:05');
INSERT INTO `sys_logininfor` VALUES (128, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-23 11:22:18');
INSERT INTO `sys_logininfor` VALUES (129, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 11:56:33');
INSERT INTO `sys_logininfor` VALUES (130, 'testuser', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-23 11:56:45');
INSERT INTO `sys_logininfor` VALUES (131, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 11:56:56');
INSERT INTO `sys_logininfor` VALUES (132, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码错误', '2026-02-23 13:37:04');
INSERT INTO `sys_logininfor` VALUES (133, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码错误', '2026-02-23 13:37:04');
INSERT INTO `sys_logininfor` VALUES (134, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 13:37:06');
INSERT INTO `sys_logininfor` VALUES (135, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-23 14:09:49');
INSERT INTO `sys_logininfor` VALUES (136, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-24 13:46:16');
INSERT INTO `sys_logininfor` VALUES (137, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-24 14:34:10');
INSERT INTO `sys_logininfor` VALUES (138, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-24 15:50:00');
INSERT INTO `sys_logininfor` VALUES (139, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-24 15:50:51');
INSERT INTO `sys_logininfor` VALUES (140, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-24 16:02:16');
INSERT INTO `sys_logininfor` VALUES (141, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-24 16:03:03');
INSERT INTO `sys_logininfor` VALUES (142, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-25 21:00:03');
INSERT INTO `sys_logininfor` VALUES (143, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-25 22:13:20');
INSERT INTO `sys_logininfor` VALUES (144, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 00:37:32');
INSERT INTO `sys_logininfor` VALUES (145, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 00:47:36');
INSERT INTO `sys_logininfor` VALUES (146, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 15:31:19');
INSERT INTO `sys_logininfor` VALUES (147, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 16:00:01');
INSERT INTO `sys_logininfor` VALUES (148, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-26 17:40:05');
INSERT INTO `sys_logininfor` VALUES (149, 'zero', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-26 18:29:05');
INSERT INTO `sys_logininfor` VALUES (150, 'zero', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-26 18:29:10');
INSERT INTO `sys_logininfor` VALUES (151, 'zero', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-26 18:29:14');
INSERT INTO `sys_logininfor` VALUES (152, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 18:29:21');
INSERT INTO `sys_logininfor` VALUES (153, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 21:47:36');
INSERT INTO `sys_logininfor` VALUES (154, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-02-26 21:54:54');
INSERT INTO `sys_logininfor` VALUES (155, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-02-26 21:55:13');
INSERT INTO `sys_logininfor` VALUES (156, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 21:55:20');
INSERT INTO `sys_logininfor` VALUES (157, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-02-26 22:12:03');
INSERT INTO `sys_logininfor` VALUES (158, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-01 15:52:09');
INSERT INTO `sys_logininfor` VALUES (159, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-01 16:00:07');
INSERT INTO `sys_logininfor` VALUES (160, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-01 16:00:11');
INSERT INTO `sys_logininfor` VALUES (161, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-01 16:00:15');
INSERT INTO `sys_logininfor` VALUES (162, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-01 16:00:22');
INSERT INTO `sys_logininfor` VALUES (163, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-01 22:31:48');
INSERT INTO `sys_logininfor` VALUES (164, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码错误', '2026-03-02 15:34:39');
INSERT INTO `sys_logininfor` VALUES (165, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-02 15:34:41');
INSERT INTO `sys_logininfor` VALUES (166, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-02 20:43:28');
INSERT INTO `sys_logininfor` VALUES (167, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-02 21:29:38');
INSERT INTO `sys_logininfor` VALUES (168, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-02 21:29:53');
INSERT INTO `sys_logininfor` VALUES (169, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-03 03:04:24');
INSERT INTO `sys_logininfor` VALUES (170, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-03 12:32:57');
INSERT INTO `sys_logininfor` VALUES (171, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-03 19:03:54');
INSERT INTO `sys_logininfor` VALUES (172, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-03 19:06:47');
INSERT INTO `sys_logininfor` VALUES (173, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-04 20:13:10');
INSERT INTO `sys_logininfor` VALUES (174, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-04 20:31:24');
INSERT INTO `sys_logininfor` VALUES (175, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-04 20:51:05');
INSERT INTO `sys_logininfor` VALUES (176, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '退出成功', '2026-03-04 20:55:09');
INSERT INTO `sys_logininfor` VALUES (177, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-04 20:55:19');
INSERT INTO `sys_logininfor` VALUES (178, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-05 23:43:14');
INSERT INTO `sys_logininfor` VALUES (179, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-08 16:58:53');
INSERT INTO `sys_logininfor` VALUES (180, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '验证码错误', '2026-03-08 16:59:19');
INSERT INTO `sys_logininfor` VALUES (181, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '验证码错误', '2026-03-08 16:59:22');
INSERT INTO `sys_logininfor` VALUES (182, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-08 16:59:25');
INSERT INTO `sys_logininfor` VALUES (183, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-08 20:21:27');
INSERT INTO `sys_logininfor` VALUES (184, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-08 20:22:13');
INSERT INTO `sys_logininfor` VALUES (185, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-08 22:44:24');
INSERT INTO `sys_logininfor` VALUES (186, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-08 22:44:28');
INSERT INTO `sys_logininfor` VALUES (187, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-08 23:18:37');
INSERT INTO `sys_logininfor` VALUES (188, 'boss', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-08 23:18:45');
INSERT INTO `sys_logininfor` VALUES (189, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '验证码已失效', '2026-03-09 21:31:04');
INSERT INTO `sys_logininfor` VALUES (190, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-09 21:31:05');
INSERT INTO `sys_logininfor` VALUES (191, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-09 21:31:14');
INSERT INTO `sys_logininfor` VALUES (192, 'boss', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-09 21:31:23');
INSERT INTO `sys_logininfor` VALUES (193, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '用户不存在/密码错误', '2026-03-09 22:08:03');
INSERT INTO `sys_logininfor` VALUES (194, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '用户不存在/密码错误', '2026-03-09 22:08:05');
INSERT INTO `sys_logininfor` VALUES (195, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '用户不存在/密码错误', '2026-03-09 22:08:10');
INSERT INTO `sys_logininfor` VALUES (196, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '验证码错误', '2026-03-09 22:08:18');
INSERT INTO `sys_logininfor` VALUES (197, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '用户不存在/密码错误', '2026-03-09 22:08:20');
INSERT INTO `sys_logininfor` VALUES (198, 'zhougf', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-09 22:08:32');
INSERT INTO `sys_logininfor` VALUES (199, 'boss', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-09 23:14:38');
INSERT INTO `sys_logininfor` VALUES (200, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-09 23:19:56');
INSERT INTO `sys_logininfor` VALUES (201, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-09 23:20:05');
INSERT INTO `sys_logininfor` VALUES (202, 'boss', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-09 23:20:25');
INSERT INTO `sys_logininfor` VALUES (203, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-12 21:27:10');
INSERT INTO `sys_logininfor` VALUES (204, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-12 21:27:15');
INSERT INTO `sys_logininfor` VALUES (205, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-12 21:27:54');
INSERT INTO `sys_logininfor` VALUES (206, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 13:05:34');
INSERT INTO `sys_logininfor` VALUES (207, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-14 14:41:33');
INSERT INTO `sys_logininfor` VALUES (208, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 14:41:38');
INSERT INTO `sys_logininfor` VALUES (209, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-14 14:42:23');
INSERT INTO `sys_logininfor` VALUES (210, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 14:42:29');
INSERT INTO `sys_logininfor` VALUES (211, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-14 15:18:53');
INSERT INTO `sys_logininfor` VALUES (212, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 15:18:59');
INSERT INTO `sys_logininfor` VALUES (213, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-14 15:20:01');
INSERT INTO `sys_logininfor` VALUES (214, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 15:20:06');
INSERT INTO `sys_logininfor` VALUES (215, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 16:08:57');
INSERT INTO `sys_logininfor` VALUES (216, 'admin', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-14 17:01:28');
INSERT INTO `sys_logininfor` VALUES (217, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-14 21:37:28');
INSERT INTO `sys_logininfor` VALUES (218, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-14 21:37:31');
INSERT INTO `sys_logininfor` VALUES (219, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 21:37:39');
INSERT INTO `sys_logininfor` VALUES (220, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '退出成功', '2026-03-14 21:39:14');
INSERT INTO `sys_logininfor` VALUES (221, 'admin', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '退出成功', '2026-03-14 21:54:20');
INSERT INTO `sys_logininfor` VALUES (222, 'admin', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '退出成功', '2026-03-14 21:54:23');
INSERT INTO `sys_logininfor` VALUES (223, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '1', '验证码已失效', '2026-03-14 22:08:50');
INSERT INTO `sys_logininfor` VALUES (224, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-14 22:08:53');
INSERT INTO `sys_logininfor` VALUES (225, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 22:23:48');
INSERT INTO `sys_logininfor` VALUES (226, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 22:28:14');
INSERT INTO `sys_logininfor` VALUES (227, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '退出成功', '2026-03-14 23:01:18');
INSERT INTO `sys_logininfor` VALUES (228, 'boss', '127.0.0.1', '内网IP', 'Edge 145', 'Windows >=10', '0', '登录成功', '2026-03-14 23:01:35');
INSERT INTO `sys_logininfor` VALUES (229, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '1', '用户不存在/密码错误', '2026-03-14 23:03:58');
INSERT INTO `sys_logininfor` VALUES (230, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-14 23:04:06');
INSERT INTO `sys_logininfor` VALUES (231, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-15 14:21:27');
INSERT INTO `sys_logininfor` VALUES (232, 'zhougf', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-15 14:50:45');
INSERT INTO `sys_logininfor` VALUES (233, 'boss', '127.0.0.1', '内网IP', 'Edge 146', 'Windows >=10', '0', '登录成功', '2026-03-15 14:51:39');
INSERT INTO `sys_logininfor` VALUES (234, 'admin', '127.0.0.1', '内网IP', 'Chrome 124', 'Windows10', '0', '登录成功', '2026-03-15 15:13:24');

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `menu_id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜单名称',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `order_num` int NULL DEFAULT 0 COMMENT '显示顺序',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '路由地址',
  `component` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '组件路径',
  `query` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '路由参数',
  `route_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '路由名称',
  `is_frame` int NULL DEFAULT 1 COMMENT '是否为外链（0是 1否）',
  `is_cache` int NULL DEFAULT 0 COMMENT '是否缓存（0缓存 1不缓存）',
  `menu_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `visible` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '菜单状态（0显示 1隐藏）',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '菜单状态（0正常 1停用）',
  `perms` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '权限标识',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '#' COMMENT '菜单图标',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '备注',
  PRIMARY KEY (`menu_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2043 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '菜单权限表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_menu
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, '系统管理', 0, 1, 'system', NULL, '', '', 1, 0, 'M', '0', '0', '', 'system', 'admin', '2026-02-14 16:15:37', '', NULL, '系统管理目录');
INSERT INTO `sys_menu` VALUES (2, '系统监控', 0, 2, 'monitor', NULL, '', '', 1, 0, 'M', '0', '0', '', 'monitor', 'admin', '2026-02-14 16:15:37', '', NULL, '系统监控目录');
INSERT INTO `sys_menu` VALUES (3, '系统工具', 0, 3, 'tool', NULL, '', '', 1, 0, 'M', '1', '1', '', 'tool', 'admin', '2026-02-14 16:15:37', 'admin', '2026-03-03 22:03:08', '系统工具目录');
INSERT INTO `sys_menu` VALUES (4, '若依官网', 0, 4, 'http://ruoyi.vip', NULL, '', '', 0, 0, 'M', '1', '1', '', 'guide', 'admin', '2026-02-14 16:15:37', 'admin', '2026-02-26 15:31:45', '若依官网地址');
INSERT INTO `sys_menu` VALUES (100, '用户管理', 1, 1, 'user', 'system/user/index', '', '', 1, 0, 'C', '0', '0', 'system:user:list', 'user', 'admin', '2026-02-14 16:15:37', '', NULL, '用户管理菜单');
INSERT INTO `sys_menu` VALUES (101, '角色管理', 1, 2, 'role', 'system/role/index', '', '', 1, 0, 'C', '0', '0', 'system:role:list', 'peoples', 'admin', '2026-02-14 16:15:37', '', NULL, '角色管理菜单');
INSERT INTO `sys_menu` VALUES (102, '菜单管理', 1, 3, 'menu', 'system/menu/index', '', '', 1, 0, 'C', '0', '0', 'system:menu:list', 'tree-table', 'admin', '2026-02-14 16:15:37', '', NULL, '菜单管理菜单');
INSERT INTO `sys_menu` VALUES (103, '部门管理', 1, 4, 'dept', 'system/dept/index', '', '', 1, 0, 'C', '0', '0', 'system:dept:list', 'tree', 'admin', '2026-02-14 16:15:37', '', NULL, '部门管理菜单');
INSERT INTO `sys_menu` VALUES (104, '岗位管理', 1, 5, 'post', 'system/post/index', '', '', 1, 0, 'C', '0', '0', 'system:post:list', 'post', 'admin', '2026-02-14 16:15:37', '', NULL, '岗位管理菜单');
INSERT INTO `sys_menu` VALUES (105, '字典管理', 1, 6, 'dict', 'system/dict/index', '', '', 1, 0, 'C', '0', '0', 'system:dict:list', 'dict', 'admin', '2026-02-14 16:15:37', '', NULL, '字典管理菜单');
INSERT INTO `sys_menu` VALUES (106, '参数设置', 1, 7, 'config', 'system/config/index', '', '', 1, 0, 'C', '0', '0', 'system:config:list', 'edit', 'admin', '2026-02-14 16:15:37', '', NULL, '参数设置菜单');
INSERT INTO `sys_menu` VALUES (107, '通知公告', 1, 8, 'notice', 'system/notice/index', '', '', 1, 0, 'C', '0', '0', 'system:notice:list', 'message', 'admin', '2026-02-14 16:15:37', '', NULL, '通知公告菜单');
INSERT INTO `sys_menu` VALUES (108, '日志管理', 1, 9, 'log', '', '', '', 1, 0, 'M', '0', '0', '', 'log', 'admin', '2026-02-14 16:15:37', '', NULL, '日志管理菜单');
INSERT INTO `sys_menu` VALUES (109, '在线用户', 2, 1, 'online', 'monitor/online/index', '', '', 1, 0, 'C', '0', '0', 'monitor:online:list', 'online', 'admin', '2026-02-14 16:15:37', '', NULL, '在线用户菜单');
INSERT INTO `sys_menu` VALUES (110, '定时任务', 2, 2, 'job', 'monitor/job/index', '', '', 1, 0, 'C', '0', '0', 'monitor:job:list', 'job', 'admin', '2026-02-14 16:15:37', '', NULL, '定时任务菜单');
INSERT INTO `sys_menu` VALUES (111, '数据监控', 2, 3, 'druid', 'monitor/druid/index', '', '', 1, 0, 'C', '0', '0', 'monitor:druid:list', 'druid', 'admin', '2026-02-14 16:15:37', '', NULL, '数据监控菜单');
INSERT INTO `sys_menu` VALUES (112, '服务监控', 2, 4, 'server', 'monitor/server/index', '', '', 1, 0, 'C', '0', '0', 'monitor:server:list', 'server', 'admin', '2026-02-14 16:15:37', '', NULL, '服务监控菜单');
INSERT INTO `sys_menu` VALUES (113, '缓存监控', 2, 5, 'cache', 'monitor/cache/index', '', '', 1, 0, 'C', '0', '0', 'monitor:cache:list', 'redis', 'admin', '2026-02-14 16:15:37', '', NULL, '缓存监控菜单');
INSERT INTO `sys_menu` VALUES (114, '缓存列表', 2, 6, 'cacheList', 'monitor/cache/list', '', '', 1, 0, 'C', '0', '0', 'monitor:cache:list', 'redis-list', 'admin', '2026-02-14 16:15:37', '', NULL, '缓存列表菜单');
INSERT INTO `sys_menu` VALUES (115, '表单构建', 3, 1, 'build', 'tool/build/index', '', '', 1, 0, 'C', '0', '0', 'tool:build:list', 'build', 'admin', '2026-02-14 16:15:37', '', NULL, '表单构建菜单');
INSERT INTO `sys_menu` VALUES (116, '代码生成', 3, 2, 'gen', 'tool/gen/index', '', '', 1, 0, 'C', '0', '0', 'tool:gen:list', 'code', 'admin', '2026-02-14 16:15:37', '', NULL, '代码生成菜单');
INSERT INTO `sys_menu` VALUES (117, '系统接口', 3, 3, 'swagger', 'tool/swagger/index', '', '', 1, 0, 'C', '0', '0', 'tool:swagger:list', 'swagger', 'admin', '2026-02-14 16:15:37', '', NULL, '系统接口菜单');
INSERT INTO `sys_menu` VALUES (500, '操作日志', 108, 1, 'operlog', 'monitor/operlog/index', '', '', 1, 0, 'C', '0', '0', 'monitor:operlog:list', 'form', 'admin', '2026-02-14 16:15:37', '', NULL, '操作日志菜单');
INSERT INTO `sys_menu` VALUES (501, '登录日志', 108, 2, 'logininfor', 'monitor/logininfor/index', '', '', 1, 0, 'C', '0', '0', 'monitor:logininfor:list', 'logininfor', 'admin', '2026-02-14 16:15:37', '', NULL, '登录日志菜单');
INSERT INTO `sys_menu` VALUES (1000, '用户查询', 100, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1001, '用户新增', 100, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1002, '用户修改', 100, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1003, '用户删除', 100, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1004, '用户导出', 100, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1005, '用户导入', 100, 6, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:import', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1006, '重置密码', 100, 7, '', '', '', '', 1, 0, 'F', '0', '0', 'system:user:resetPwd', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1007, '角色查询', 101, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1008, '角色新增', 101, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1009, '角色修改', 101, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1010, '角色删除', 101, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1011, '角色导出', 101, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:role:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1012, '菜单查询', 102, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1013, '菜单新增', 102, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1014, '菜单修改', 102, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1015, '菜单删除', 102, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:menu:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1016, '部门查询', 103, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1017, '部门新增', 103, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1018, '部门修改', 103, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1019, '部门删除', 103, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:dept:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1020, '岗位查询', 104, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1021, '岗位新增', 104, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1022, '岗位修改', 104, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1023, '岗位删除', 104, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1024, '岗位导出', 104, 5, '', '', '', '', 1, 0, 'F', '0', '0', 'system:post:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1025, '字典查询', 105, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1026, '字典新增', 105, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1027, '字典修改', 105, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1028, '字典删除', 105, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1029, '字典导出', 105, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:dict:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1030, '参数查询', 106, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1031, '参数新增', 106, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1032, '参数修改', 106, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1033, '参数删除', 106, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1034, '参数导出', 106, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:config:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1035, '公告查询', 107, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1036, '公告新增', 107, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1037, '公告修改', 107, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1038, '公告删除', 107, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'system:notice:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1039, '操作查询', 500, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:operlog:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1040, '操作删除', 500, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:operlog:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1041, '日志导出', 500, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:operlog:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1042, '登录查询', 501, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:logininfor:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1043, '登录删除', 501, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:logininfor:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1044, '日志导出', 501, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:logininfor:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1045, '账户解锁', 501, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:logininfor:unlock', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1046, '在线查询', 109, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1047, '批量强退', 109, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:batchLogout', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1048, '单条强退', 109, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:online:forceLogout', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1049, '任务查询', 110, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1050, '任务新增', 110, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:add', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1051, '任务修改', 110, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1052, '任务删除', 110, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1053, '状态修改', 110, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:changeStatus', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1054, '任务导出', 110, 6, '#', '', '', '', 1, 0, 'F', '0', '0', 'monitor:job:export', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1055, '生成查询', 116, 1, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:query', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1056, '生成修改', 116, 2, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:edit', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1057, '生成删除', 116, 3, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:remove', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1058, '导入代码', 116, 4, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:import', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1059, '预览代码', 116, 5, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:preview', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (1060, '生成代码', 116, 6, '#', '', '', '', 1, 0, 'F', '0', '0', 'tool:gen:code', '#', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2000, '场地运营', 0, 5, 'gym', NULL, '', '', 1, 0, 'M', '0', '0', '', 'example', 'admin', '2026-02-16 18:33:47', '', NULL, '体育场地业务目录');
INSERT INTO `sys_menu` VALUES (2001, '首页', 0, 0, 'dashboard', 'gym/dashboard/index', '', '', 1, 0, 'C', '0', '0', 'gym:dashboard:list', 'dashboard', 'admin', '2026-02-16 18:33:47', 'admin', '2026-03-04 21:08:39', '');
INSERT INTO `sys_menu` VALUES (2002, '场地管理', 2000, 2, 'venue', 'gym/venue/index', '', '', 1, 0, 'C', '0', '0', 'gym:venue:list', 'build', 'admin', '2026-02-16 18:33:47', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2003, '预约管理', 2000, 3, 'booking', 'gym/booking/index', '', '', 1, 0, 'C', '0', '0', 'gym:booking:list', 'form', 'admin', '2026-02-16 18:33:47', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2004, '公告管理', 2000, 4, 'announcement', 'gym/announcement/index', '', '', 1, 0, 'C', '0', '0', 'gym:announcement:list', 'message', 'admin', '2026-02-16 18:33:47', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2005, '评价管理', 2000, 5, 'review', 'gym/review/index', NULL, '', 1, 0, 'C', '0', '0', 'gym:review:list', 'message', 'admin', '2026-02-26 00:38:12', '', NULL, '评价管理菜单');
INSERT INTO `sys_menu` VALUES (2006, '评价查询', 2005, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:query', '#', 'admin', '2026-02-26 00:38:12', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2007, '评价删除', 2005, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:remove', '#', 'admin', '2026-02-26 00:38:12', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2008, '评价回复', 2005, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:reply', '#', 'admin', '2026-02-26 00:38:12', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2009, '评价修改(显示/隐藏)', 2005, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:edit', '#', 'admin', '2026-02-26 00:38:12', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2010, '视频审核', 2000, 6, 'video', 'gym/video/index', NULL, '', 1, 0, 'C', '0', '0', 'gym:video:list', 'eye', 'admin', '2026-02-26 20:09:11', 'admin', '2026-03-02 22:15:01', '');
INSERT INTO `sys_menu` VALUES (2011, '轮播图管理', 2000, 9, 'banner', 'gym/banner/index', NULL, '', 1, 0, 'C', '0', '0', 'gym:banner:list', 'icon', 'admin', '2026-03-01 20:03:44', 'admin', '2026-03-02 22:15:10', '轮播图管理菜单');
INSERT INTO `sys_menu` VALUES (2012, '轮播图查询', 2011, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:query', '#', 'admin', '2026-03-01 20:03:44', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2013, '轮播图新增', 2011, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:add', '#', 'admin', '2026-03-01 20:03:44', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2014, '轮播图修改', 2011, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:edit', '#', 'admin', '2026-03-01 20:03:44', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2015, '轮播图删除', 2011, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:remove', '#', 'admin', '2026-03-01 20:03:44', '', NULL, '');
INSERT INTO `sys_menu` VALUES (2020, '场地查询', 2002, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:venue:list', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '场地查询按钮');
INSERT INTO `sys_menu` VALUES (2021, '场地新增', 2002, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:venue:add', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '场地新增按钮');
INSERT INTO `sys_menu` VALUES (2022, '场地修改', 2002, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:venue:edit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '场地修改按钮');
INSERT INTO `sys_menu` VALUES (2023, '场地删除', 2002, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:venue:remove', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '场地删除按钮');
INSERT INTO `sys_menu` VALUES (2024, '预约查询', 2003, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:booking:list', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '预约查询按钮');
INSERT INTO `sys_menu` VALUES (2025, '预约详情', 2003, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:booking:query', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '预约详情按钮');
INSERT INTO `sys_menu` VALUES (2026, '预约处理', 2003, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:booking:edit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '预约处理按钮');
INSERT INTO `sys_menu` VALUES (2027, '公告查询', 2004, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:announcement:list', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '公告查询按钮');
INSERT INTO `sys_menu` VALUES (2028, '公告新增', 2004, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:announcement:add', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '公告新增按钮');
INSERT INTO `sys_menu` VALUES (2029, '公告修改', 2004, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:announcement:edit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '公告修改按钮');
INSERT INTO `sys_menu` VALUES (2030, '公告删除', 2004, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:announcement:remove', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '公告删除按钮');
INSERT INTO `sys_menu` VALUES (2031, '评价查询', 2005, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:query', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '评价查询按钮');
INSERT INTO `sys_menu` VALUES (2032, '评价回复', 2005, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:reply', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '评价回复按钮');
INSERT INTO `sys_menu` VALUES (2033, '评价修改', 2005, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:edit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '评价修改按钮');
INSERT INTO `sys_menu` VALUES (2034, '评价删除', 2005, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:review:remove', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '评价删除按钮');
INSERT INTO `sys_menu` VALUES (2035, '视频查询', 2010, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:video:list', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '视频查询按钮');
INSERT INTO `sys_menu` VALUES (2036, '发布视频', 2010, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:video:add', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '发布视频按钮');
INSERT INTO `sys_menu` VALUES (2037, '视频审核', 2010, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:video:audit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '视频审核按钮');
INSERT INTO `sys_menu` VALUES (2038, '轮播图查询', 2011, 1, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:list', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '轮播图查询按钮');
INSERT INTO `sys_menu` VALUES (2039, '轮播图详情', 2011, 2, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:query', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '轮播图详情按钮');
INSERT INTO `sys_menu` VALUES (2040, '轮播图新增', 2011, 3, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:add', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '轮播图新增按钮');
INSERT INTO `sys_menu` VALUES (2041, '轮播图修改', 2011, 4, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:edit', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '轮播图修改按钮');
INSERT INTO `sys_menu` VALUES (2042, '轮播图删除', 2011, 5, '#', '', NULL, '', 1, 0, 'F', '0', '0', 'gym:banner:remove', '#', 'admin', '2026-03-14 22:49:16', '', NULL, '轮播图删除按钮');

-- ----------------------------
-- Table structure for sys_notice
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice`;
CREATE TABLE `sys_notice`  (
  `notice_id` int NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  `notice_title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '公告标题',
  `notice_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '公告类型（1通知 2公告）',
  `notice_content` longblob NULL COMMENT '公告内容',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '公告状态（0正常 1关闭）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`notice_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '通知公告表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_notice
-- ----------------------------
INSERT INTO `sys_notice` VALUES (11, 'test1', '1', 0x3C703E787878783C2F703E, '0', 'admin', '2026-03-02 23:16:59', 'admin', '2026-03-04 22:09:16', NULL);
INSERT INTO `sys_notice` VALUES (12, 'test2', '2', 0x3C703E787878783C2F703E, '0', 'admin', '2026-03-08 20:53:39', '', NULL, NULL);
INSERT INTO `sys_notice` VALUES (19, 'test3', '1', 0x3C703E3C696D67207372633D222F6465762D6170692F70726F66696C652F75706C6F61642F323032362F30332F31342F32613239336664666231366434373937383635656330343763333331663035665F3230323630333134323035323136413030312E6A7067223E3C2F703E, '0', 'admin', '2026-03-14 20:52:22', '', NULL, NULL);
INSERT INTO `sys_notice` VALUES (20, 'test4', '2', 0x3C703E3C696D67207372633D222F6465762D6170692F70726F66696C652F75706C6F61642F323032362F30332F31342F36643065626132623439353134653661613432656234313130623165356239665F3230323630333134323035323532413030322E6A7067223E3C2F703E, '0', 'admin', '2026-03-14 20:52:53', 'admin', '2026-03-14 20:53:12', NULL);
INSERT INTO `sys_notice` VALUES (21, 'test', '2', 0x3C703E3132333132333132333132333C696D67207372633D222F6465762D6170692F70726F66696C652F75706C6F61642F323032362F30332F31342F33636236336335613565393034663932616662346532313937346338626432315F3230323630333134323035343035413030332E6A7067223E3C2F703E, '0', 'admin', '2026-03-14 20:54:10', 'boss', '2026-03-14 23:12:41', NULL);
INSERT INTO `sys_notice` VALUES (22, 'test5', '1', 0x3C703E3132333132736473643C696D67207372633D22687474703A2F2F6C6F63616C686F73743A393039302F70726F66696C652F75706C6F61642F323032362F30332F31342F30343339393966646564346434373938613832613138613436373965333236345F3230323630333134323233303036413030312E6A7067223E3C2F703E, '0', 'boss', '2026-03-14 22:30:08', '', NULL, NULL);

-- ----------------------------
-- Table structure for sys_oper_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_oper_log`;
CREATE TABLE `sys_oper_log`  (
  `oper_id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志主键',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '模块标题',
  `business_type` int NULL DEFAULT 0 COMMENT '业务类型（0其它 1新增 2修改 3删除）',
  `method` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '方法名称',
  `request_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求方式',
  `operator_type` int NULL DEFAULT 0 COMMENT '操作类别（0其它 1后台用户 2手机端用户）',
  `oper_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作人员',
  `dept_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '部门名称',
  `oper_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求URL',
  `oper_ip` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '主机地址',
  `oper_location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '操作地点',
  `oper_param` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '请求参数',
  `json_result` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '返回参数',
  `status` int NULL DEFAULT 0 COMMENT '操作状态（0正常 1异常）',
  `error_msg` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '错误消息',
  `oper_time` datetime NULL DEFAULT NULL COMMENT '操作时间',
  `cost_time` bigint NULL DEFAULT 0 COMMENT '消耗时间',
  PRIMARY KEY (`oper_id`) USING BTREE,
  INDEX `idx_sys_oper_log_bt`(`business_type` ASC) USING BTREE,
  INDEX `idx_sys_oper_log_s`(`status` ASC) USING BTREE,
  INDEX `idx_sys_oper_log_ot`(`oper_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 314 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '操作日志记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_oper_log
-- ----------------------------
INSERT INTO `sys_oper_log` VALUES (100, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'admin', '研发部门', '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":120,\"bookingDate\":\"2026-02-21\",\"bookingId\":10006,\"bookingNo\":\"2026022004863\",\"checkInCode\":\"373241\",\"courtId\":1009,\"endTime\":\"09:00\",\"params\":{},\"startTime\":\"08:00\",\"status\":1,\"userId\":1,\"userPhone\":\"15888888888\",\"venueId\":101} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022004863\",\"code\":200,\"bookingId\":10006,\"checkInCode\":\"373241\"}', 0, NULL, '2026-02-20 12:10:41', 314);
INSERT INTO `sys_oper_log` VALUES (101, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'admin', '研发部门', '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":60,\"bookingDate\":\"2026-02-22\",\"bookingId\":10007,\"bookingNo\":\"2026022173656\",\"checkInCode\":\"872096\",\"courtId\":1004,\"endTime\":\"09:00\",\"params\":{},\"startTime\":\"08:00\",\"status\":0,\"userId\":1,\"userPhone\":\"15888888888\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022173656\",\"code\":200,\"bookingId\":10007,\"checkInCode\":\"872096\"}', 0, NULL, '2026-02-21 18:38:41', 247);
INSERT INTO `sys_oper_log` VALUES (102, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'admin', '研发部门', '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":80,\"bookingDate\":\"2026-02-22\",\"bookingId\":10008,\"bookingNo\":\"2026022148862\",\"checkInCode\":\"483050\",\"courtId\":1005,\"endTime\":\"09:00\",\"params\":{},\"startTime\":\"08:00\",\"status\":0,\"userId\":1,\"userPhone\":\"15888888888\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022148862\",\"code\":200,\"bookingId\":10008,\"checkInCode\":\"483050\"}', 0, NULL, '2026-02-21 18:47:21', 37);
INSERT INTO `sys_oper_log` VALUES (103, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/pay/10008', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-02-21 18:47:33', 16);
INSERT INTO `sys_oper_log` VALUES (104, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/pay/10007', '127.0.0.1', '内网IP', '{\"payType\":\"1\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-02-21 18:54:46', 15);
INSERT INTO `sys_oper_log` VALUES (105, '取消预约', 2, 'com.gymsys.web.controller.gym.GymBookingController.cancel()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/cancel/10008', '127.0.0.1', '内网IP', '10008 {\"cancelReason\":\"用户主动取消\",\"params\":{}} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-21 21:06:56', 10);
INSERT INTO `sys_oper_log` VALUES (106, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'admin', '研发部门', '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":500,\"bookingDate\":\"2026-02-22\",\"bookingId\":10009,\"bookingNo\":\"2026022152951\",\"checkInCode\":\"UN8J9BRW\",\"courtId\":1013,\"endTime\":\"10:00\",\"params\":{},\"startTime\":\"09:00\",\"status\":0,\"userId\":1,\"userPhone\":\"15888888888\",\"venueId\":103} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022152951\",\"code\":200,\"bookingId\":10009,\"checkInCode\":\"UN8J9BRW\"}', 0, NULL, '2026-02-21 21:27:25', 359);
INSERT INTO `sys_oper_log` VALUES (107, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'admin', '研发部门', '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-22\",\"bookingId\":10010,\"bookingNo\":\"2026022190975\",\"checkInCode\":\"ENW2YFBX\",\"courtId\":1001,\"endTime\":\"10:00\",\"params\":{},\"startTime\":\"09:00\",\"status\":0,\"userId\":1,\"userPhone\":\"15888888888\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022190975\",\"code\":200,\"bookingId\":10010,\"checkInCode\":\"ENW2YFBX\"}', 0, NULL, '2026-02-21 22:17:33', 381);
INSERT INTO `sys_oper_log` VALUES (108, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'testuser', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"bookingId\":10011,\"bookingNo\":\"2026022339435\",\"checkInCode\":\"KA7XYSJL\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 10:52:35\",\"startTime\":\"08:00\",\"status\":0,\"userId\":100,\"userPhone\":\"13800138001\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022339435\",\"code\":200,\"bookingId\":10011,\"checkInCode\":\"KA7XYSJL\"}', 0, NULL, '2026-02-23 10:37:36', 49);
INSERT INTO `sys_oper_log` VALUES (109, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'testuser', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"startTime\":\"08:00\",\"userId\":100,\"userPhone\":\"13800138001\",\"venueId\":100} ', '{\"msg\":\"该场地在该时段已被预约，请选择其他时段\",\"code\":500}', 0, NULL, '2026-02-23 10:37:43', 8);
INSERT INTO `sys_oper_log` VALUES (110, '参数管理', 2, 'com.gymsys.web.controller.system.SysConfigController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/config', '127.0.0.1', '内网IP', '{\"configId\":5,\"configKey\":\"sys.account.registerUser\",\"configName\":\"账号自助-是否开启用户注册功能\",\"configType\":\"Y\",\"configValue\":\"true\",\"createBy\":\"admin\",\"createTime\":\"2026-02-14 16:15:37\",\"params\":{},\"remark\":\"是否开启注册用户功能（true开启，false关闭）\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-23 10:58:06', 43);
INSERT INTO `sys_oper_log` VALUES (111, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"bookingId\":10012,\"bookingNo\":\"2026022399116\",\"checkInCode\":\"MNK2SWSY\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 12:12:22\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022399116\",\"code\":200,\"bookingId\":10012,\"checkInCode\":\"MNK2SWSY\"}', 0, NULL, '2026-02-23 11:57:22', 57);
INSERT INTO `sys_oper_log` VALUES (112, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"bookingId\":10013,\"bookingNo\":\"2026022365210\",\"checkInCode\":\"YRDP2RMQ\",\"courtId\":1001,\"endTime\":\"10:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 12:12:39\",\"startTime\":\"09:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022365210\",\"code\":200,\"bookingId\":10013,\"checkInCode\":\"YRDP2RMQ\"}', 0, NULL, '2026-02-23 11:57:39', 16);
INSERT INTO `sys_oper_log` VALUES (113, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-25\",\"bookingId\":10014,\"bookingNo\":\"2026022389731\",\"checkInCode\":\"W5XFX3VY\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 12:14:10\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022389731\",\"code\":200,\"bookingId\":10014,\"checkInCode\":\"W5XFX3VY\"}', 0, NULL, '2026-02-23 11:59:10', 21);
INSERT INTO `sys_oper_log` VALUES (114, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-25\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"startTime\":\"08:00\",\"userId\":101,\"venueId\":100} ', '{\"msg\":\"该场地在该时段已被预约，请选择其他时段\",\"code\":500}', 0, NULL, '2026-02-23 11:59:15', 9);
INSERT INTO `sys_oper_log` VALUES (115, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"bookingId\":10015,\"bookingNo\":\"2026022333349\",\"checkInCode\":\"2STWY86H\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 13:57:34\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022333349\",\"code\":200,\"bookingId\":10015,\"checkInCode\":\"2STWY86H\"}', 0, NULL, '2026-02-23 13:42:34', 33);
INSERT INTO `sys_oper_log` VALUES (116, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-24\",\"bookingId\":10016,\"bookingNo\":\"2026022318303\",\"checkInCode\":\"PQQ449YP\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-23 14:24:04\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022318303\",\"code\":200,\"bookingId\":10016,\"checkInCode\":\"PQQ449YP\"}', 0, NULL, '2026-02-23 14:09:04', 201);
INSERT INTO `sys_oper_log` VALUES (117, '预约核销', 2, 'com.gymsys.web.controller.gym.GymBookingController.checkIn()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/checkIn/10007', '127.0.0.1', '内网IP', '10007 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-23 17:26:05', 34);
INSERT INTO `sys_oper_log` VALUES (118, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":30,\"bookingDate\":\"2026-02-25\",\"bookingId\":10017,\"bookingNo\":\"2026022426974\",\"checkInCode\":\"V4N9Z9\",\"courtId\":1014,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-24 14:51:03\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":104} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022426974\",\"code\":200,\"bookingId\":10017,\"checkInCode\":\"V4N9Z9\"}', 0, NULL, '2026-02-24 14:36:03', 35);
INSERT INTO `sys_oper_log` VALUES (119, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10017', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-02-24 14:36:17', 16);
INSERT INTO `sys_oper_log` VALUES (120, '预约核销', 2, 'com.gymsys.web.controller.gym.GymBookingController.checkIn()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/checkIn/10017', '127.0.0.1', '内网IP', '10017 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-24 14:36:44', 9);
INSERT INTO `sys_oper_log` VALUES (121, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-25 16:31:13', 37);
INSERT INTO `sys_oper_log` VALUES (122, '菜单管理', 3, 'com.gymsys.web.controller.system.SysMenuController.remove()', 'DELETE', 1, 'admin', '研发部门', '/system/menu/4', '127.0.0.1', '内网IP', '4 ', '{\"msg\":\"菜单已分配,不允许删除\",\"code\":601}', 0, NULL, '2026-02-26 15:31:37', 58);
INSERT INTO `sys_oper_log` VALUES (123, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"createTime\":\"2026-02-14 16:15:37\",\"icon\":\"guide\",\"isCache\":\"0\",\"isFrame\":\"0\",\"menuId\":4,\"menuName\":\"若依官网\",\"menuType\":\"M\",\"orderNum\":4,\"params\":{},\"parentId\":0,\"path\":\"http://ruoyi.vip\",\"perms\":\"\",\"query\":\"\",\"routeName\":\"\",\"status\":\"1\",\"updateBy\":\"admin\",\"visible\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 15:31:45', 74);
INSERT INTO `sys_oper_log` VALUES (124, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-02-27\",\"bookingId\":10018,\"bookingNo\":\"2026022623002\",\"checkInCode\":\"UQBK6B\",\"courtId\":1002,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-02-26 16:24:42\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026022623002\",\"code\":200,\"bookingId\":10018,\"checkInCode\":\"UQBK6B\"}', 0, NULL, '2026-02-26 16:09:42', 55);
INSERT INTO `sys_oper_log` VALUES (125, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10018', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-02-26 16:09:52', 17);
INSERT INTO `sys_oper_log` VALUES (126, '预约核销', 2, 'com.gymsys.web.controller.gym.GymBookingController.checkIn()', 'PUT', 1, 'admin', '研发部门', '/gym/booking/checkIn/10018', '127.0.0.1', '内网IP', '10018 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 16:10:21', 9);
INSERT INTO `sys_oper_log` VALUES (127, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"params\":{},\"rating\":4,\"userId\":101} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymReviewMapper.selectCount', '2026-02-26 16:10:45', 29);
INSERT INTO `sys_oper_log` VALUES (128, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"params\":{},\"rating\":4,\"userId\":101} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymReviewMapper.selectCount', '2026-02-26 16:10:53', 0);
INSERT INTO `sys_oper_log` VALUES (129, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"params\":{},\"rating\":4,\"userId\":101} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymReviewMapper.selectCount', '2026-02-26 16:11:09', 1);
INSERT INTO `sys_oper_log` VALUES (130, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"params\":{},\"rating\":4,\"userId\":101} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymReviewMapper.selectCount', '2026-02-26 16:11:18', 0);
INSERT INTO `sys_oper_log` VALUES (131, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"params\":{},\"rating\":4,\"userId\":101} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymReviewMapper.selectCount', '2026-02-26 16:11:46', 0);
INSERT INTO `sys_oper_log` VALUES (132, '订单评价', 1, 'com.gymsys.web.controller.gym.GymBookingController.review()', 'POST', 1, 'zhougf', NULL, '/gym/booking/review', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"createTime\":\"2026-02-26 16:20:09\",\"params\":{},\"rating\":4,\"reviewId\":3,\"status\":\"0\",\"userId\":101,\"venueId\":100} ', '{\"msg\":\"评价成功\",\"code\":200}', 0, NULL, '2026-02-26 16:20:09', 228);
INSERT INTO `sys_oper_log` VALUES (133, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"1772425225\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:06:36', 30);
INSERT INTO `sys_oper_log` VALUES (134, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"17724262268\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:09:31', 16);
INSERT INTO `sys_oper_log` VALUES (135, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"17708662222\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:18:37', 23);
INSERT INTO `sys_oper_log` VALUES (136, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"13322223333\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:31:15', 16);
INSERT INTO `sys_oper_log` VALUES (137, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"13322245555\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:37:27', 20);
INSERT INTO `sys_oper_log` VALUES (138, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updatePwd()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile/updatePwd', '127.0.0.1', '内网IP', '{} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 17:40:00', 234);
INSERT INTO `sys_oper_log` VALUES (139, '收藏管理', 1, 'com.gymsys.web.controller.gym.GymFavoriteController.add()', 'POST', 1, 'zhougf', NULL, '/gym/favorite', '127.0.0.1', '内网IP', '{\"createTime\":\"2026-02-26 19:14:13\",\"favoriteId\":1,\"params\":{},\"userId\":101,\"venueId\":100} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 19:14:13', 286);
INSERT INTO `sys_oper_log` VALUES (140, '收藏管理', 3, 'com.gymsys.web.controller.gym.GymFavoriteController.cancel()', 'DELETE', 1, 'zhougf', NULL, '/gym/favorite/cancel/100', '127.0.0.1', '内网IP', '100 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 19:24:08', 17);
INSERT INTO `sys_oper_log` VALUES (141, '收藏管理', 1, 'com.gymsys.web.controller.gym.GymFavoriteController.add()', 'POST', 1, 'zhougf', NULL, '/gym/favorite', '127.0.0.1', '内网IP', '{\"createTime\":\"2026-02-26 19:24:24\",\"favoriteId\":2,\"params\":{},\"userId\":101,\"venueId\":101} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 19:24:24', 24);
INSERT INTO `sys_oper_log` VALUES (142, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"f677a56c90384c28867136a5ae993621.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/f677a56c90384c28867136a5ae993621.mp4\"}', 0, NULL, '2026-02-26 21:15:31', 2154);
INSERT INTO `sys_oper_log` VALUES (143, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"2ade44eac4834fbeb3b250355aec09a0.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/2ade44eac4834fbeb3b250355aec09a0.mp4\"}', 0, NULL, '2026-02-26 21:20:07', 1459);
INSERT INTO `sys_oper_log` VALUES (144, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"c98415de16ce4bd787350827bf615e3a.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/c98415de16ce4bd787350827bf615e3a.jpg\"}', 0, NULL, '2026-02-26 21:55:44', 268);
INSERT INTO `sys_oper_log` VALUES (145, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"8c52d9b21d9f4a4a8092a72f6b9ea3f2.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/8c52d9b21d9f4a4a8092a72f6b9ea3f2.mp4\"}', 0, NULL, '2026-02-26 21:55:45', 851);
INSERT INTO `sys_oper_log` VALUES (146, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.upload()', 'POST', 1, 'zhougf', NULL, '/gym/video/upload', '127.0.0.1', '内网IP', '{\"authorId\":101,\"authorName\":\"zhougf\",\"category\":\"网球\",\"coverUrl\":\"http://192.168.209.133:9000/gym-sys/c98415de16ce4bd787350827bf615e3a.jpg\",\"createBy\":\"zhougf\",\"createTime\":\"2026-02-26 21:55:45\",\"description\":\"sfsda\",\"duration\":\"00:11\",\"params\":{},\"status\":0,\"title\":\"13231\",\"videoUrl\":\"http://192.168.209.133:9000/gym-sys/8c52d9b21d9f4a4a8092a72f6b9ea3f2.mp4\",\"views\":0} ', NULL, 1, 'Invalid bound statement (not found): com.gymsys.system.mapper.GymVideoMapper.insert', '2026-02-26 21:55:45', 21);
INSERT INTO `sys_oper_log` VALUES (147, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"156eea6ec2f1436c95232798a969be53.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/156eea6ec2f1436c95232798a969be53.jpg\"}', 0, NULL, '2026-02-26 22:02:02', 258);
INSERT INTO `sys_oper_log` VALUES (148, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"c6537be5c7fe447294aada2ddd3adcf2.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/c6537be5c7fe447294aada2ddd3adcf2.mp4\"}', 0, NULL, '2026-02-26 22:02:03', 840);
INSERT INTO `sys_oper_log` VALUES (149, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.upload()', 'POST', 1, 'zhougf', NULL, '/gym/video/upload', '127.0.0.1', '内网IP', '{\"authorId\":101,\"authorName\":\"zhougf\",\"category\":\"网球\",\"coverUrl\":\"http://192.168.209.133:9000/gym-sys/156eea6ec2f1436c95232798a969be53.jpg\",\"createBy\":\"zhougf\",\"createTime\":\"2026-02-26 22:02:03\",\"description\":\"\",\"duration\":\"00:11\",\"params\":{},\"status\":0,\"title\":\"ygjhy\",\"videoId\":100,\"videoUrl\":\"http://192.168.209.133:9000/gym-sys/c6537be5c7fe447294aada2ddd3adcf2.mp4\",\"views\":0} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 22:02:03', 23);
INSERT INTO `sys_oper_log` VALUES (150, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"status\":1,\"videoId\":100} ', NULL, 1, '\r\n### Error updating database.  Cause: org.apache.ibatis.binding.BindingException: Parameter \'title\' not found. Available parameters are [param1, et]\r\n### The error may exist in file [E:\\JavaStudy\\work\\graduate_pro\\GymSys\\gymsys-system\\target\\classes\\mapper\\system\\GymVideoMapper.xml]\r\n### The error may involve com.gymsys.system.mapper.GymVideoMapper.updateById\r\n### The error occurred while executing an update\r\n### Cause: org.apache.ibatis.binding.BindingException: Parameter \'title\' not found. Available parameters are [param1, et]', '2026-02-26 22:26:00', 2);
INSERT INTO `sys_oper_log` VALUES (151, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"status\":1,\"videoId\":100} ', NULL, 1, '\r\n### Error updating database.  Cause: org.apache.ibatis.binding.BindingException: Parameter \'title\' not found. Available parameters are [param1, et]\r\n### The error may exist in file [E:\\JavaStudy\\work\\graduate_pro\\GymSys\\gymsys-system\\target\\classes\\mapper\\system\\GymVideoMapper.xml]\r\n### The error may involve com.gymsys.system.mapper.GymVideoMapper.updateById\r\n### The error occurred while executing an update\r\n### Cause: org.apache.ibatis.binding.BindingException: Parameter \'title\' not found. Available parameters are [param1, et]', '2026-02-26 22:31:59', 2);
INSERT INTO `sys_oper_log` VALUES (152, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"status\":1,\"videoId\":100} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-02-26 22:38:43', 25);
INSERT INTO `sys_oper_log` VALUES (153, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"fedc6b6e85f24b29abfe03074b48fa54.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/fedc6b6e85f24b29abfe03074b48fa54.jpg\"}', 0, NULL, '2026-02-26 23:14:04', 188);
INSERT INTO `sys_oper_log` VALUES (154, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"cdf54c608197403cbadb787902373956.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/cdf54c608197403cbadb787902373956.jpg\"}', 0, NULL, '2026-03-01 16:18:37', 435);
INSERT INTO `sys_oper_log` VALUES (155, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"广州市天河区体育西路299号\",\"avgRating\":4.3,\"bookingRule\":\"提前30分钟到场签到\",\"cancelPolicy\":1,\"closeTime\":\"22:00\",\"coordinate\":\"113.33,23.14\",\"courtCount\":5,\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"delFlag\":\"0\",\"facilities\":\"[{\\\"name\\\":\\\"停车场\\\",\\\"icon\\\":\\\"Van\\\"},{\\\"name\\\":\\\"WiFi\\\",\\\"icon\\\":\\\"Connection\\\"},{\\\"name\\\":\\\"更衣室\\\",\\\"icon\\\":\\\"Coffee\\\"},{\\\"name\\\":\\\"饮水机\\\",\\\"icon\\\":\\\"Coffee\\\"}]\",\"images\":\"http://192.168.209.133:9000/gym-sys/cdf54c608197403cbadb787902373956.jpg\",\"intro\":\"拥有20片标准塑胶场地，灯光充足，配套设施完善。国际赛事级别场馆，冷气开放。\",\"minPrice\":50,\"openTime\":\"08:00\",\"params\":{},\"phone\":\"020-88881001\",\"reschedulePolicy\":0,\"status\":\"0\",\"tags\":\"羽毛球,室内,空调\",\"updateBy\":\"admin\",\"venueId\":100,\"venueName\":\"天河体育中心羽毛球馆\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 16:18:39', 26);
INSERT INTO `sys_oper_log` VALUES (156, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"698951e650414912ba1d1b41810ac323.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/698951e650414912ba1d1b41810ac323.jpg\"}', 0, NULL, '2026-03-01 16:19:18', 54);
INSERT INTO `sys_oper_log` VALUES (157, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"12873e643fe24555976c461013c8dc7c.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/12873e643fe24555976c461013c8dc7c.jpg\"}', 0, NULL, '2026-03-01 18:01:25', 154);
INSERT INTO `sys_oper_log` VALUES (158, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"4c940a3be12240c8888c5a3be7efa749.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/4c940a3be12240c8888c5a3be7efa749.jpg\"}', 0, NULL, '2026-03-01 18:21:18', 112);
INSERT INTO `sys_oper_log` VALUES (159, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"253494a125864be0aba867821f78813c.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/253494a125864be0aba867821f78813c.jpg\"}', 0, NULL, '2026-03-01 18:21:27', 70);
INSERT INTO `sys_oper_log` VALUES (160, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"7074f17922294da589187993eb449f11.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/7074f17922294da589187993eb449f11.jpg\"}', 0, NULL, '2026-03-01 18:21:35', 69);
INSERT INTO `sys_oper_log` VALUES (161, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"广州市天河区奥体路1号\",\"bookingRule\":\"提前15分钟到场\",\"cancelPolicy\":1,\"closeTime\":\"22:00\",\"coordinate\":\"113.35,23.12\",\"courtCount\":4,\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"delFlag\":\"0\",\"facilities\":\"[{\\\"name\\\":\\\"停车场\\\",\\\"icon\\\":\\\"Van\\\"},{\\\"name\\\":\\\"淋浴间\\\",\\\"icon\\\":\\\"Coffee\\\"},{\\\"name\\\":\\\"储物柜\\\",\\\"icon\\\":\\\"Coffee\\\"}]\",\"images\":\"http://192.168.209.133:9000/gym-sys/7074f17922294da589187993eb449f11.jpg\",\"intro\":\"室内标准篮球场4个，木质地板，专业照明。提供篮球租赁服务。\",\"minPrice\":120,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"020-88881002\",\"reschedulePolicy\":0,\"status\":\"0\",\"tags\":\"篮球,室内,空调,淋浴\",\"updateBy\":\"admin\",\"venueId\":101,\"venueName\":\"奥体中心篮球馆\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 18:21:37', 11);
INSERT INTO `sys_oper_log` VALUES (162, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"a2bdcb690c744fb3bb08b2a2c13fd863.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/a2bdcb690c744fb3bb08b2a2c13fd863.jpg\"}', 0, NULL, '2026-03-01 18:21:44', 52);
INSERT INTO `sys_oper_log` VALUES (163, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"39efe54747db4b65ac2d3ed156333729.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/39efe54747db4b65ac2d3ed156333729.jpg\"}', 0, NULL, '2026-03-01 18:22:19', 83);
INSERT INTO `sys_oper_log` VALUES (164, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"fe0d46dcb3ad4502959dfb125cd4019d.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/fe0d46dcb3ad4502959dfb125cd4019d.jpg\"}', 0, NULL, '2026-03-01 18:22:36', 63);
INSERT INTO `sys_oper_log` VALUES (165, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"9d46878318cf4a628145cd7f1ac24c2c.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/9d46878318cf4a628145cd7f1ac24c2c.jpg\"}', 0, NULL, '2026-03-01 18:23:58', 194);
INSERT INTO `sys_oper_log` VALUES (166, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"2f30715985c247c7bd8578177384b076.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/2f30715985c247c7bd8578177384b076.jpg\"}', 0, NULL, '2026-03-01 19:21:52', 68);
INSERT INTO `sys_oper_log` VALUES (167, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"广州市天河区体育西路299号\",\"avgRating\":4.3,\"bookingRule\":\"提前30分钟到场签到\",\"cancelPolicy\":1,\"closeTime\":\"22:00\",\"coordinate\":\"113.33,23.14\",\"courtCount\":5,\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"delFlag\":\"0\",\"facilities\":\"[{\\\"name\\\":\\\"停车场\\\",\\\"icon\\\":\\\"Van\\\"},{\\\"name\\\":\\\"WiFi\\\",\\\"icon\\\":\\\"Connection\\\"},{\\\"name\\\":\\\"更衣室\\\",\\\"icon\\\":\\\"Coffee\\\"},{\\\"name\\\":\\\"饮水机\\\",\\\"icon\\\":\\\"Coffee\\\"}]\",\"images\":\"http://192.168.209.133:9000/gym-sys/cdf54c608197403cbadb787902373956.jpg,http://192.168.209.133:9000/gym-sys/2f30715985c247c7bd8578177384b076.jpg\",\"intro\":\"拥有20片标准塑胶场地，灯光充足，配套设施完善。国际赛事级别场馆，冷气开放。\",\"minPrice\":50,\"openTime\":\"08:00\",\"params\":{},\"phone\":\"020-88881001\",\"reschedulePolicy\":0,\"status\":\"0\",\"tags\":\"羽毛球,室内,空调\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-01 16:18:39\",\"venueId\":100,\"venueName\":\"天河体育中心羽毛球馆\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 19:21:54', 9);
INSERT INTO `sys_oper_log` VALUES (168, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"32ddbf02bb7a46f3aae4162d5158c15a.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/32ddbf02bb7a46f3aae4162d5158c15a.jpg\"}', 0, NULL, '2026-03-01 20:30:44', 572);
INSERT INTO `sys_oper_log` VALUES (169, '轮播图管理', 2, 'com.gymsys.web.controller.gym.GymBannerController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/banner', '127.0.0.1', '内网IP', '{\"bannerId\":10,\"bannerTitle\":\"春季运动季 - 全场8折\",\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"imageUrl\":\"http://192.168.209.133:9000/gym-sys/32ddbf02bb7a46f3aae4162d5158c15a.jpg\",\"linkUrl\":\"/promotion/spring\",\"params\":{},\"sortOrder\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 20:31:50', 35);
INSERT INTO `sys_oper_log` VALUES (170, '轮播图管理', 2, 'com.gymsys.web.controller.gym.GymBannerController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/banner', '127.0.0.1', '内网IP', '{\"bannerId\":10,\"bannerTitle\":\"春季运动季 - 全场8折\",\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"imageUrl\":\"http://192.168.209.133:9000/gym-sys/32ddbf02bb7a46f3aae4162d5158c15a.jpg\",\"linkUrl\":\"/user/venue/100\",\"params\":{},\"sortOrder\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 21:54:47', 21);
INSERT INTO `sys_oper_log` VALUES (171, '轮播图管理', 2, 'com.gymsys.web.controller.gym.GymBannerController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/banner', '127.0.0.1', '内网IP', '{\"bannerId\":11,\"bannerTitle\":\"新馆开业 - 珠江新城游泳馆\",\"createBy\":\"admin\",\"createTime\":\"2026-02-16 16:59:46\",\"imageUrl\":\"/images/banner/new_pool.jpg\",\"linkUrl\":\"/user/venue/101\",\"params\":{},\"sortOrder\":2,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 22:12:39', 6);
INSERT INTO `sys_oper_log` VALUES (172, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"rejectReason\":\"涉黄\",\"status\":2,\"videoId\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 22:13:58', 32);
INSERT INTO `sys_oper_log` VALUES (173, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"status\":1,\"videoId\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 22:14:02', 6);
INSERT INTO `sys_oper_log` VALUES (174, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"5100733fe96f42e3b63a7849757984a5.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/5100733fe96f42e3b63a7849757984a5.jpg\"}', 0, NULL, '2026-03-01 23:32:47', 782);
INSERT INTO `sys_oper_log` VALUES (175, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"ba9cc334de8a4f34bc898ce79da0a42a.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/ba9cc334de8a4f34bc898ce79da0a42a.jpg\"}', 0, NULL, '2026-03-01 23:32:54', 76);
INSERT INTO `sys_oper_log` VALUES (176, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxxxx\",\"closeTime\":\"21:00\",\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/5100733fe96f42e3b63a7849757984a5.jpg,http://192.168.209.133:9000/gym-sys/ba9cc334de8a4f34bc898ce79da0a42a.jpg\",\"intro\":\"dd\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"133\",\"status\":\"0\",\"tags\":\"\",\"venueId\":106,\"venueName\":\"独立test\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-01 23:33:01', 19);
INSERT INTO `sys_oper_log` VALUES (177, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxxxx\",\"closeTime\":\"21:00\",\"courtCount\":0,\"createBy\":\"admin\",\"createTime\":\"2026-03-01 23:33:01\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/5100733fe96f42e3b63a7849757984a5.jpg,http://192.168.209.133:9000/gym-sys/ba9cc334de8a4f34bc898ce79da0a42a.jpg\",\"intro\":\"dd\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"133\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"venueId\":106,\"venueName\":\"独立test\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 18:42:54', 53);
INSERT INTO `sys_oper_log` VALUES (178, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"91445ca69f774e569eecec1186996247.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/91445ca69f774e569eecec1186996247.jpg\"}', 0, NULL, '2026-03-02 20:19:21', 858);
INSERT INTO `sys_oper_log` VALUES (179, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxx\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/91445ca69f774e569eecec1186996247.jpg\",\"intro\":\"adasd\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"xx\",\"status\":\"0\",\"tags\":\"\",\"venueId\":107,\"venueName\":\"test独立1\",\"venueType\":2} ', NULL, 1, '\r\n### Error updating database.  Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'sport_type_id\' cannot be null\r\n### The error may exist in file [E:\\JavaStudy\\work\\graduate_pro\\GymSys\\gymsys-system\\target\\classes\\mapper\\system\\GymCourtMapper.xml]\r\n### The error may involve com.gymsys.system.mapper.GymCourtMapper.insertCourt-Inline\r\n### The error occurred while setting parameters\r\n### SQL: insert into gym_court (             venue_id, sport_type_id, court_name, court_number,             price_default, status, sort_order, del_flag, create_by, create_time         ) values (             ?, ?, ?, ?,             ?, ?, ?, \'0\', ?, sysdate()         )\r\n### Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'sport_type_id\' cannot be null\n; Column \'sport_type_id\' cannot be null', '2026-03-02 20:19:26', 333);
INSERT INTO `sys_oper_log` VALUES (180, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxx\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/91445ca69f774e569eecec1186996247.jpg\",\"intro\":\"adasd\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"xx\",\"status\":\"0\",\"tags\":\"\",\"venueId\":108,\"venueName\":\"test独立1\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:22:18', 71);
INSERT INTO `sys_oper_log` VALUES (181, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxx\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/91445ca69f774e569eecec1186996247.jpg\",\"intro\":\"adasd\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"xx\",\"status\":\"0\",\"tags\":\"\",\"venueId\":109,\"venueName\":\"test独立1\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:22:18', 78);
INSERT INTO `sys_oper_log` VALUES (182, '场馆管理', 3, 'com.gymsys.web.controller.gym.GymVenueController.remove()', 'DELETE', 1, 'admin', '研发部门', '/gym/venue/108', '127.0.0.1', '内网IP', '[108] ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:40:18', 62);
INSERT INTO `sys_oper_log` VALUES (183, '场馆管理', 3, 'com.gymsys.web.controller.gym.GymVenueController.remove()', 'DELETE', 1, 'admin', '研发部门', '/gym/venue/109', '127.0.0.1', '内网IP', '[109] ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:40:22', 9);
INSERT INTO `sys_oper_log` VALUES (184, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"e021773508ce4ff89c0fa88000116770.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/e021773508ce4ff89c0fa88000116770.jpg\"}', 0, NULL, '2026-03-02 20:42:57', 670);
INSERT INTO `sys_oper_log` VALUES (185, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/e021773508ce4ff89c0fa88000116770.jpg\",\"intro\":\"\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"status\":\"0\",\"tags\":\"\",\"venueId\":110,\"venueName\":\"独立test1\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:43:00', 50);
INSERT INTO `sys_oper_log` VALUES (186, '场馆管理', 3, 'com.gymsys.web.controller.gym.GymVenueController.remove()', 'DELETE', 1, 'admin', '研发部门', '/gym/venue/110', '127.0.0.1', '内网IP', '[110] ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:53:49', 56);
INSERT INTO `sys_oper_log` VALUES (187, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"1349a2027aad4f4d8f4273334d957bfb.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/1349a2027aad4f4d8f4273334d957bfb.jpg\"}', 0, NULL, '2026-03-02 20:54:09', 632);
INSERT INTO `sys_oper_log` VALUES (188, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/1349a2027aad4f4d8f4273334d957bfb.jpg\",\"intro\":\"\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":200,\"status\":\"0\",\"tags\":\"\",\"venueId\":111,\"venueName\":\"独立test1\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 20:54:14', 62);
INSERT INTO `sys_oper_log` VALUES (189, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxx\",\"closeTime\":\"22:00\",\"courts\":[],\"createBy\":\"admin\",\"images\":\"\",\"intro\":\"dfsdxc\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"12easd\",\"priceDefault\":30,\"status\":\"0\",\"tags\":\"\",\"venueId\":112,\"venueName\":\"独立test2\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 21:38:44', 135);
INSERT INTO `sys_oper_log` VALUES (190, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"908bf0875b8f4a109392bc6d0042dab5.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\"}', 0, NULL, '2026-03-02 21:39:24', 830);
INSERT INTO `sys_oper_log` VALUES (191, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"status\":\"0\",\"venueId\":113},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"status\":\"0\",\"venueId\":113}],\"createBy\":\"admin\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"status\":\"0\",\"tags\":\"\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 21:39:28', 29);
INSERT INTO `sys_oper_log` VALUES (192, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/video/index\",\"createTime\":\"2026-02-26 20:09:11\",\"icon\":\"eye\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2010,\"menuName\":\"教学视频审核\",\"menuType\":\"C\",\"orderNum\":6,\"params\":{},\"parentId\":2000,\"path\":\"video\",\"perms\":\"gym:video:list\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:15:02', 43);
INSERT INTO `sys_oper_log` VALUES (193, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/banner/index\",\"createTime\":\"2026-03-01 20:03:44\",\"icon\":\"icon\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2011,\"menuName\":\"轮播图管理\",\"menuType\":\"C\",\"orderNum\":9,\"params\":{},\"parentId\":2000,\"path\":\"banner\",\"perms\":\"gym:banner:list\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:15:10', 19);
INSERT INTO `sys_oper_log` VALUES (194, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":100,\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:16:29', 50);
INSERT INTO `sys_oper_log` VALUES (195, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":103,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-02 22:16:29\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:17:10', 17);
INSERT INTO `sys_oper_log` VALUES (196, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"sportTypeId\":100,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"sportTypeId\":100,\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":100,\"sportTypeName\":\"足球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-02 22:17:10\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:21:40', 118);
INSERT INTO `sys_oper_log` VALUES (197, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"sportTypeId\":102,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"sportTypeId\":102,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":102,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-02 22:21:40\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:27:46', 89);
INSERT INTO `sys_oper_log` VALUES (198, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"sportTypeId\":100,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"sportTypeId\":100,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":100,\"sportTypeName\":\"网球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-02 22:27:46\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:34:02', 109);
INSERT INTO `sys_oper_log` VALUES (199, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"dfasdf\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1023,\"courtName\":\"1号\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"sportTypeId\":101,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"},{\"courtId\":1024,\"courtName\":\"2号\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":40,\"sortOrder\":2,\"sportTypeId\":101,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"venueId\":113,\"venueName\":\"综合test\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:39:28\",\"delFlag\":\"0\",\"images\":\"http://192.168.209.133:9000/gym-sys/908bf0875b8f4a109392bc6d0042dab5.jpg\",\"intro\":\"\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":30,\"sportTypeId\":101,\"sportTypeName\":\"羽毛球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-02 22:34:02\",\"venueId\":113,\"venueName\":\"综合test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:44:05', 219);
INSERT INTO `sys_oper_log` VALUES (200, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"xxx\",\"closeTime\":\"22:00\",\"courtCount\":1,\"courts\":[{\"courtId\":1022,\"courtName\":\"独立test2\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:38:44\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":30,\"sortOrder\":1,\"sportTypeId\":105,\"status\":\"0\",\"venueId\":112,\"venueName\":\"独立test2\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-02 21:38:44\",\"delFlag\":\"0\",\"images\":\"\",\"intro\":\"dfsdxc\",\"minPrice\":30,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"12easd\",\"priceDefault\":30,\"sportTypeId\":105,\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"admin\",\"venueId\":112,\"venueName\":\"独立test2\",\"venueType\":2} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-02 22:44:49', 62);
INSERT INTO `sys_oper_log` VALUES (201, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courts\":[{\"courtId\":1025,\"courtName\":\"1\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"params\":{},\"priceDefault\":10,\"sortOrder\":1,\"sportTypeId\":104,\"status\":\"0\",\"venueId\":114}],\"createBy\":\"admin\",\"images\":\"\",\"intro\":\"\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"sportTypeId\":104,\"status\":\"0\",\"tags\":\"\",\"venueId\":114,\"venueName\":\"test\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 00:04:18', 371);
INSERT INTO `sys_oper_log` VALUES (202, '场馆管理', 1, 'com.gymsys.web.controller.gym.GymVenueController.add()', 'POST', 1, 'admin', '研发部门', '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courts\":[{\"courtId\":1026,\"courtName\":\"1\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"params\":{},\"priceDefault\":10,\"sortOrder\":1,\"sportTypeId\":102,\"status\":\"0\",\"venueId\":115},{\"courtId\":1027,\"courtName\":\"2\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"params\":{},\"priceDefault\":20,\"sortOrder\":2,\"sportTypeId\":102,\"status\":\"0\",\"venueId\":115}],\"createBy\":\"admin\",\"images\":\"\",\"intro\":\"\",\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"sportTypeId\":102,\"status\":\"0\",\"tags\":\"\",\"venueId\":115,\"venueName\":\"test2\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 00:25:47', 291);
INSERT INTO `sys_oper_log` VALUES (203, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":10,\"bookingDate\":\"2026-03-03\",\"bookingId\":10019,\"bookingNo\":\"2026030373985\",\"checkInCode\":\"VRUY4K\",\"courtId\":1026,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-03-03 00:41:02\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":115} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030373985\",\"code\":200,\"bookingId\":10019,\"checkInCode\":\"VRUY4K\"}', 0, NULL, '2026-03-03 00:26:02', 46);
INSERT INTO `sys_oper_log` VALUES (204, '取消预约', 2, 'com.gymsys.web.controller.gym.GymBookingController.cancel()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/cancel/10021', '127.0.0.1', '内网IP', '10021 {\"cancelReason\":\"用户主动取消\",\"params\":{}} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 18:56:21', 41);
INSERT INTO `sys_oper_log` VALUES (205, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":120,\"bookingDate\":\"2026-03-04\",\"bookingId\":10022,\"bookingNo\":\"2026030356323\",\"checkInCode\":\"5EQHH4\",\"courtId\":1008,\"endTime\":\"11:00\",\"params\":{},\"payExpireTime\":\"2026-03-03 19:11:38\",\"startTime\":\"10:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":101} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030356323\",\"code\":200,\"bookingId\":10022,\"checkInCode\":\"5EQHH4\"}', 0, NULL, '2026-03-03 18:56:38', 35);
INSERT INTO `sys_oper_log` VALUES (206, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":80,\"bookingDate\":\"2026-03-04\",\"courtId\":1010,\"endTime\":\"08:00\",\"params\":{},\"startTime\":\"07:00\",\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":102} ', '{\"msg\":\"\\r\\n### Error querying database.  Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\r\\n### The error may exist in file [E:\\\\JavaStudy\\\\work\\\\graduate_pro\\\\GymSys\\\\gymsys-system\\\\target\\\\classes\\\\mapper\\\\system\\\\GymTimeSlotMapper.xml]\\r\\n### The error may involve defaultParameterMap\\r\\n### The error occurred while setting parameters\\r\\n### SQL: select ts.slot_id, ts.court_id, ts.slot_date, ts.start_time, ts.end_time, ts.price, ts.status,                 ts.lock_version, ts.lock_time, ts.create_time, ts.update_time,                c.court_name, v.venue_id, v.venue_name         from gym_time_slot ts         left join gym_court c on ts.court_id = c.court_id         left join gym_venue v on c.venue_id = v.venue_id               where court_id = ? and slot_date = ?         order by start_time asc\\r\\n### Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\n; Column \'court_id\' in where clause is ambiguous\",\"code\":500}', 0, NULL, '2026-03-03 21:00:07', 513);
INSERT INTO `sys_oper_log` VALUES (207, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":80,\"bookingDate\":\"2026-03-04\",\"courtId\":1010,\"endTime\":\"08:00\",\"params\":{},\"startTime\":\"07:00\",\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":102} ', '{\"msg\":\"\\r\\n### Error querying database.  Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\r\\n### The error may exist in file [E:\\\\JavaStudy\\\\work\\\\graduate_pro\\\\GymSys\\\\gymsys-system\\\\target\\\\classes\\\\mapper\\\\system\\\\GymTimeSlotMapper.xml]\\r\\n### The error may involve defaultParameterMap\\r\\n### The error occurred while setting parameters\\r\\n### SQL: select ts.slot_id, ts.court_id, ts.slot_date, ts.start_time, ts.end_time, ts.price, ts.status,                 ts.lock_version, ts.lock_time, ts.create_time, ts.update_time,                c.court_name, v.venue_id, v.venue_name         from gym_time_slot ts         left join gym_court c on ts.court_id = c.court_id         left join gym_venue v on c.venue_id = v.venue_id               where court_id = ? and slot_date = ?         order by start_time asc\\r\\n### Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\n; Column \'court_id\' in where clause is ambiguous\",\"code\":500}', 0, NULL, '2026-03-03 21:00:17', 30);
INSERT INTO `sys_oper_log` VALUES (208, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":80,\"bookingDate\":\"2026-03-04\",\"courtId\":1010,\"endTime\":\"08:00\",\"params\":{},\"startTime\":\"07:00\",\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":102} ', '{\"msg\":\"\\r\\n### Error querying database.  Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\r\\n### The error may exist in file [E:\\\\JavaStudy\\\\work\\\\graduate_pro\\\\GymSys\\\\gymsys-system\\\\target\\\\classes\\\\mapper\\\\system\\\\GymTimeSlotMapper.xml]\\r\\n### The error may involve defaultParameterMap\\r\\n### The error occurred while setting parameters\\r\\n### SQL: select ts.slot_id, ts.court_id, ts.slot_date, ts.start_time, ts.end_time, ts.price, ts.status,                 ts.lock_version, ts.lock_time, ts.create_time, ts.update_time,                c.court_name, v.venue_id, v.venue_name         from gym_time_slot ts         left join gym_court c on ts.court_id = c.court_id         left join gym_venue v on c.venue_id = v.venue_id               where court_id = ? and slot_date = ?         order by start_time asc\\r\\n### Cause: java.sql.SQLIntegrityConstraintViolationException: Column \'court_id\' in where clause is ambiguous\\n; Column \'court_id\' in where clause is ambiguous\",\"code\":500}', 0, NULL, '2026-03-03 21:00:38', 88);
INSERT INTO `sys_oper_log` VALUES (209, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":80,\"bookingDate\":\"2026-03-04\",\"bookingId\":10025,\"bookingNo\":\"2026030304528\",\"checkInCode\":\"CWQPJC\",\"courtId\":1010,\"endTime\":\"08:00\",\"params\":{},\"payExpireTime\":\"2026-03-03 21:19:13\",\"startTime\":\"07:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":102} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030304528\",\"code\":200,\"bookingId\":10025,\"checkInCode\":\"CWQPJC\"}', 0, NULL, '2026-03-03 21:04:13', 913);
INSERT INTO `sys_oper_log` VALUES (210, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"9e0603fd2d08474f9acdc94cfa726965.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/9e0603fd2d08474f9acdc94cfa726965.jpg\"}', 0, NULL, '2026-03-03 21:39:03', 1171);
INSERT INTO `sys_oper_log` VALUES (211, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"4f90ddd87d32423c80604128caee94a8.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/4f90ddd87d32423c80604128caee94a8.jpg\"}', 0, NULL, '2026-03-03 21:40:57', 95);
INSERT INTO `sys_oper_log` VALUES (212, '轮播图管理', 1, 'com.gymsys.web.controller.gym.GymBannerController.add()', 'POST', 1, 'admin', '研发部门', '/gym/banner', '127.0.0.1', '内网IP', '{\"bannerId\":13,\"bannerTitle\":\"test\",\"createBy\":\"admin\",\"imageUrl\":\"http://192.168.209.133:9000/gym-sys/4f90ddd87d32423c80604128caee94a8.jpg\",\"linkUrl\":\"/user/venue/114\",\"params\":{},\"sortOrder\":1,\"status\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 21:41:02', 38);
INSERT INTO `sys_oper_log` VALUES (213, '轮播图管理', 3, 'com.gymsys.web.controller.gym.GymBannerController.remove()', 'DELETE', 1, 'admin', '研发部门', '/gym/banner/12', '127.0.0.1', '内网IP', '[12] ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 21:42:02', 19);
INSERT INTO `sys_oper_log` VALUES (214, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"createTime\":\"2026-02-14 16:15:37\",\"icon\":\"tool\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":3,\"menuName\":\"系统工具\",\"menuType\":\"M\",\"orderNum\":3,\"params\":{},\"parentId\":0,\"path\":\"tool\",\"perms\":\"\",\"query\":\"\",\"routeName\":\"\",\"status\":\"1\",\"updateBy\":\"admin\",\"visible\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-03 22:03:08', 61);
INSERT INTO `sys_oper_log` VALUES (215, '角色管理', 1, 'com.gymsys.web.controller.system.SysRoleController.add()', 'POST', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createBy\":\"admin\",\"deptCheckStrictly\":true,\"deptIds\":[],\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"manager\",\"roleName\":\"管理员\",\"roleSort\":1,\"status\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 20:49:32', 415);
INSERT INTO `sys_oper_log` VALUES (216, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"管理员\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 20:49:55', 96);
INSERT INTO `sys_oper_log` VALUES (217, '用户管理', 1, 'com.gymsys.web.controller.system.SysUserController.add()', 'POST', 1, 'admin', '研发部门', '/system/user', '127.0.0.1', '内网IP', '{\"admin\":false,\"createBy\":\"admin\",\"nickName\":\"boss\",\"params\":{},\"postIds\":[],\"roleIds\":[101],\"status\":\"0\",\"userId\":102,\"userName\":\"boss\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 20:50:28', 193);
INSERT INTO `sys_oper_log` VALUES (218, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 20:50:42', 82);
INSERT INTO `sys_oper_log` VALUES (219, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'boss', NULL, '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[2000,1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"boss\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:01:29', 78);
INSERT INTO `sys_oper_log` VALUES (220, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:03:00', 47);
INSERT INTO `sys_oper_log` VALUES (221, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/dashboard/index\",\"createTime\":\"2026-02-16 18:33:47\",\"icon\":\"dashboard\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2001,\"menuName\":\"运营仪表盘\",\"menuType\":\"C\",\"orderNum\":1,\"params\":{},\"parentId\":2000,\"path\":\"dashboard\",\"perms\":\"gym:dashboard:list\",\"query\":\"\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:03:48', 32);
INSERT INTO `sys_oper_log` VALUES (222, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/dashboard/index\",\"createTime\":\"2026-02-16 18:33:47\",\"icon\":\"dashboard\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2001,\"menuName\":\"运营仪表盘\",\"menuType\":\"C\",\"orderNum\":1,\"params\":{},\"parentId\":2000,\"path\":\"dashboard\",\"perms\":\"gym:dashboard:list\",\"query\":\"\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:04:09', 21);
INSERT INTO `sys_oper_log` VALUES (223, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/dashboard/index\",\"createTime\":\"2026-02-16 18:33:47\",\"icon\":\"dashboard\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2001,\"menuName\":\"首页\",\"menuType\":\"C\",\"orderNum\":1,\"params\":{},\"parentId\":0,\"path\":\"dashboard\",\"perms\":\"gym:dashboard:list\",\"query\":\"\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:05:04', 26);
INSERT INTO `sys_oper_log` VALUES (224, '菜单管理', 2, 'com.gymsys.web.controller.system.SysMenuController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/menu', '127.0.0.1', '内网IP', '{\"children\":[],\"component\":\"gym/dashboard/index\",\"createTime\":\"2026-02-16 18:33:47\",\"icon\":\"dashboard\",\"isCache\":\"0\",\"isFrame\":\"1\",\"menuId\":2001,\"menuName\":\"首页\",\"menuType\":\"C\",\"orderNum\":0,\"params\":{},\"parentId\":0,\"path\":\"dashboard\",\"perms\":\"gym:dashboard:list\",\"query\":\"\",\"routeName\":\"\",\"status\":\"0\",\"updateBy\":\"admin\",\"visible\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-04 21:08:39', 27);
INSERT INTO `sys_oper_log` VALUES (225, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"8abc7ef63e9c47a4a334de2fc061727f.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/8abc7ef63e9c47a4a334de2fc061727f.jpg\"}', 0, NULL, '2026-03-08 20:47:45', 245);
INSERT INTO `sys_oper_log` VALUES (226, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'admin', '研发部门', '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"ac23c5238fc9461380a973a0da5500a0.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/ac23c5238fc9461380a973a0da5500a0.mp4\"}', 0, NULL, '2026-03-08 20:47:45', 579);
INSERT INTO `sys_oper_log` VALUES (227, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.adminUpload()', 'POST', 1, 'admin', '研发部门', '/gym/video/adminUpload', '127.0.0.1', '内网IP', '{\"authorId\":1,\"authorName\":\"若依\",\"category\":\"游泳\",\"coverUrl\":\"http://192.168.209.133:9000/gym-sys/8abc7ef63e9c47a4a334de2fc061727f.jpg\",\"createBy\":\"admin\",\"createTime\":\"2026-03-08 20:47:45\",\"description\":\"xxxx\",\"duration\":\"00:10\",\"params\":{},\"status\":1,\"title\":\"adminTest\",\"videoId\":101,\"videoUrl\":\"http://192.168.209.133:9000/gym-sys/ac23c5238fc9461380a973a0da5500a0.mp4\",\"views\":0} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-08 20:47:46', 21);
INSERT INTO `sys_oper_log` VALUES (228, '评价管理', 2, 'com.gymsys.web.controller.gym.GymReviewController.reply()', 'PUT', 1, 'admin', '研发部门', '/gym/review/reply', '127.0.0.1', '内网IP', '{\"bookingId\":10018,\"comment\":\"gjgjhgjk\",\"createTime\":\"2026-02-26 16:20:09\",\"images\":\"\",\"params\":{},\"rating\":4,\"reply\":\"test\",\"reviewId\":3,\"status\":\"0\",\"userId\":101,\"venueId\":100} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-08 20:59:50', 8);
INSERT INTO `sys_oper_log` VALUES (229, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-03-09\",\"bookingId\":10028,\"bookingNo\":\"2026030846261\",\"checkInCode\":\"BLTQ7C\",\"courtId\":1002,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-03-08 22:24:15\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030846261\",\"code\":200,\"bookingId\":10028,\"checkInCode\":\"BLTQ7C\"}', 0, NULL, '2026-03-08 22:09:15', 387);
INSERT INTO `sys_oper_log` VALUES (230, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10028', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-08 22:14:25', 16);
INSERT INTO `sys_oper_log` VALUES (231, '取消预约', 2, 'com.gymsys.web.controller.gym.GymBookingController.cancel()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/cancel/10028', '127.0.0.1', '内网IP', '10028 {\"cancelReason\":\"用户主动取消\",\"params\":{}} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-08 22:14:36', 13);
INSERT INTO `sys_oper_log` VALUES (232, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":200,\"bookingDate\":\"2026-03-09\",\"bookingId\":10029,\"bookingNo\":\"2026030850122\",\"checkInCode\":\"GWGSEC\",\"courtId\":1006,\"endTime\":\"10:00\",\"params\":{},\"payExpireTime\":\"2026-03-08 22:30:31\",\"startTime\":\"09:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":101} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030850122\",\"code\":200,\"bookingId\":10029,\"checkInCode\":\"GWGSEC\"}', 0, NULL, '2026-03-08 22:15:31', 74);
INSERT INTO `sys_oper_log` VALUES (233, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10029', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-08 22:15:38', 9);
INSERT INTO `sys_oper_log` VALUES (234, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-03-09\",\"bookingId\":10030,\"bookingNo\":\"2026030855396\",\"checkInCode\":\"LKL8CD\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-03-08 22:31:05\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030855396\",\"code\":200,\"bookingId\":10030,\"checkInCode\":\"LKL8CD\"}', 0, NULL, '2026-03-08 22:16:05', 68);
INSERT INTO `sys_oper_log` VALUES (235, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10030', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-08 22:16:12', 7);
INSERT INTO `sys_oper_log` VALUES (236, '用户头像', 2, 'com.gymsys.web.controller.system.SysProfileController.avatar()', 'POST', 1, 'zhougf', NULL, '/system/user/profile/avatar', '127.0.0.1', '内网IP', '', '{\"msg\":\"操作成功\",\"imgUrl\":\"/profile/avatar/2026/03/08/4b926924ef40439e825523d3dad772d2.jpg\",\"code\":200}', 0, NULL, '2026-03-08 22:39:53', 119);
INSERT INTO `sys_oper_log` VALUES (237, '用户头像', 2, 'com.gymsys.web.controller.system.SysProfileController.avatar()', 'POST', 1, 'zhougf', NULL, '/system/user/profile/avatar', '127.0.0.1', '内网IP', '', '{\"msg\":\"操作成功\",\"imgUrl\":\"/profile/avatar/2026/03/08/a5843dcb3b994e3a94779265cb8a7f5b.jpg\",\"code\":200}', 0, NULL, '2026-03-08 22:43:36', 17);
INSERT INTO `sys_oper_log` VALUES (238, '用户头像', 2, 'com.gymsys.web.controller.system.SysProfileController.avatar()', 'POST', 1, 'zhougf', NULL, '/system/user/profile/avatar', '127.0.0.1', '内网IP', '', '{\"msg\":\"操作成功\",\"imgUrl\":\"/profile/avatar/2026/03/08/dc25778f94d34e39be03e0c18eff5779.jpg\",\"code\":200}', 0, NULL, '2026-03-08 22:43:40', 15);
INSERT INTO `sys_oper_log` VALUES (239, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"25b01a02f8d74dddbd734014f04f21ec.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/25b01a02f8d74dddbd734014f04f21ec.jpg\"}', 0, NULL, '2026-03-09 00:04:23', 273);
INSERT INTO `sys_oper_log` VALUES (240, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"e9c2be01f6d94cb8a4b505fe3920d775.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/e9c2be01f6d94cb8a4b505fe3920d775.mp4\"}', 0, NULL, '2026-03-09 00:04:24', 768);
INSERT INTO `sys_oper_log` VALUES (241, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.upload()', 'POST', 1, 'zhougf', NULL, '/gym/video/upload', '127.0.0.1', '内网IP', '{\"authorId\":101,\"authorName\":\"zhougf\",\"category\":\"足球\",\"coverUrl\":\"http://192.168.209.133:9000/gym-sys/25b01a02f8d74dddbd734014f04f21ec.jpg\",\"createBy\":\"zhougf\",\"createTime\":\"2026-03-09 00:04:24\",\"description\":\"sdffaxxtest\",\"duration\":\"00:26\",\"params\":{},\"status\":0,\"title\":\"zhougftest\",\"videoId\":102,\"videoUrl\":\"http://192.168.209.133:9000/gym-sys/e9c2be01f6d94cb8a4b505fe3920d775.mp4\",\"views\":0} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-09 00:04:24', 25);
INSERT INTO `sys_oper_log` VALUES (242, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":120,\"bookingDate\":\"2026-03-10\",\"bookingId\":10031,\"bookingNo\":\"2026030956827\",\"checkInCode\":\"S22SPH\",\"courtId\":1008,\"endTime\":\"10:00\",\"params\":{},\"payExpireTime\":\"2026-03-09 22:23:44\",\"startTime\":\"09:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":101} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026030956827\",\"code\":200,\"bookingId\":10031,\"checkInCode\":\"S22SPH\"}', 0, NULL, '2026-03-09 22:08:44', 203);
INSERT INTO `sys_oper_log` VALUES (243, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10031', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-09 22:08:56', 16);
INSERT INTO `sys_oper_log` VALUES (244, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 22:59:58', 478);
INSERT INTO `sys_oper_log` VALUES (245, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:00:04', 5);
INSERT INTO `sys_oper_log` VALUES (246, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:00:16', 6);
INSERT INTO `sys_oper_log` VALUES (247, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:04:13', 13);
INSERT INTO `sys_oper_log` VALUES (248, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:05:43', 8);
INSERT INTO `sys_oper_log` VALUES (249, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:05:53', 10);
INSERT INTO `sys_oper_log` VALUES (250, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:06:41', 310);
INSERT INTO `sys_oper_log` VALUES (251, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:08:01', 13);
INSERT INTO `sys_oper_log` VALUES (252, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:09:06', 9);
INSERT INTO `sys_oper_log` VALUES (253, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-09 23:11:04', 8);
INSERT INTO `sys_oper_log` VALUES (254, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"bcea0601ebaf43a399f5e0f87a197aec.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/bcea0601ebaf43a399f5e0f87a197aec.jpg\"}', 0, NULL, '2026-03-09 23:20:38', 579);
INSERT INTO `sys_oper_log` VALUES (255, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":10,\"bookingDate\":\"2026-03-13\",\"bookingId\":10032,\"bookingNo\":\"2026031331028\",\"checkInCode\":\"ZC7BTY\",\"courtId\":1026,\"endTime\":\"10:00\",\"params\":{},\"payExpireTime\":\"2026-03-13 00:50:04\",\"startTime\":\"09:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":115} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026031331028\",\"code\":200,\"bookingId\":10032,\"checkInCode\":\"ZC7BTY\"}', 0, NULL, '2026-03-13 00:35:04', 891);
INSERT INTO `sys_oper_log` VALUES (256, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"39a7b30f6b2a4d5a93b35a1c14bf1c02.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/39a7b30f6b2a4d5a93b35a1c14bf1c02.mp4\"}', 0, NULL, '2026-03-14 18:47:01', 114);
INSERT INTO `sys_oper_log` VALUES (257, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"a796fe4071b649c3ad997139abcd8bbe.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/a796fe4071b649c3ad997139abcd8bbe.mp4\"}', 0, NULL, '2026-03-14 18:47:04', 98);
INSERT INTO `sys_oper_log` VALUES (258, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"00d6876f6a474019bb9688d2b06a25fc.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/00d6876f6a474019bb9688d2b06a25fc.mp4\"}', 0, NULL, '2026-03-14 18:47:10', 138);
INSERT INTO `sys_oper_log` VALUES (259, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"2793423a5f984c10aebd1620ada91774.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/2793423a5f984c10aebd1620ada91774.mp4\"}', 0, NULL, '2026-03-14 18:47:14', 83);
INSERT INTO `sys_oper_log` VALUES (260, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"9372560d697d4b2db91d5e4fac08c0c7.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/9372560d697d4b2db91d5e4fac08c0c7.mp4\"}', 0, NULL, '2026-03-14 18:47:33', 92);
INSERT INTO `sys_oper_log` VALUES (261, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"723d46bb4b1c408989c7cea42b01a18c.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/723d46bb4b1c408989c7cea42b01a18c.mp4\"}', 0, NULL, '2026-03-14 18:47:39', 108);
INSERT INTO `sys_oper_log` VALUES (262, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"da9b1696ca674bbb929a997df0e90cae.jpg\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/da9b1696ca674bbb929a997df0e90cae.jpg\"}', 0, NULL, '2026-03-14 19:06:48', 470);
INSERT INTO `sys_oper_log` VALUES (263, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"e6579be53b6346b688ac9cd740d19521.mp4\",\"code\":200,\"url\":\"http://192.168.209.133:9000/gym-sys/e6579be53b6346b688ac9cd740d19521.mp4\"}', 0, NULL, '2026-03-14 19:06:50', 1755);
INSERT INTO `sys_oper_log` VALUES (264, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.upload()', 'POST', 1, 'zhougf', NULL, '/gym/video/upload', '127.0.0.1', '内网IP', '{\"authorId\":101,\"authorName\":\"zhougf\",\"category\":\"篮球\",\"coverUrl\":\"http://192.168.209.133:9000/gym-sys/da9b1696ca674bbb929a997df0e90cae.jpg\",\"createBy\":\"zhougf\",\"createTime\":\"2026-03-14 19:06:50\",\"description\":\"123\",\"duration\":\"00:15\",\"params\":{},\"status\":0,\"title\":\"1321\",\"videoId\":103,\"videoUrl\":\"http://192.168.209.133:9000/gym-sys/e6579be53b6346b688ac9cd740d19521.mp4\",\"views\":0} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 19:06:50', 61);
INSERT INTO `sys_oper_log` VALUES (265, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"status\":1,\"videoId\":103} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 19:07:42', 36);
INSERT INTO `sys_oper_log` VALUES (266, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"13322245555\",\"sex\":\"0\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 19:29:19', 55);
INSERT INTO `sys_oper_log` VALUES (267, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updatePwd()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile/updatePwd', '127.0.0.1', '内网IP', '{} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 19:29:40', 287);
INSERT INTO `sys_oper_log` VALUES (268, '教学视频', 2, 'com.gymsys.web.controller.gym.GymVideoController.audit()', 'PUT', 1, 'admin', '研发部门', '/gym/video/audit', '127.0.0.1', '内网IP', '{\"params\":{},\"rejectReason\":\"123\",\"status\":2,\"videoId\":102} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 19:30:10', 18);
INSERT INTO `sys_oper_log` VALUES (269, '个人信息', 2, 'com.gymsys.web.controller.system.SysProfileController.updateProfile()', 'PUT', 1, 'zhougf', NULL, '/system/user/profile', '127.0.0.1', '内网IP', '{\"admin\":false,\"email\":\"255634884@qq.com\",\"nickName\":\"zhougf\",\"params\":{},\"phonenumber\":\"13322245555\",\"sex\":\"1\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 21:38:50', 86);
INSERT INTO `sys_oper_log` VALUES (270, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"13f3ec864cf74293a7925f39b98d86cf.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=13f3ec864cf74293a7925f39b98d86cf.jpg\"}', 0, NULL, '2026-03-14 22:10:28', 471);
INSERT INTO `sys_oper_log` VALUES (271, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"3ec9ad0609854f8685293fd26a0aea71.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=3ec9ad0609854f8685293fd26a0aea71.jpg\"}', 0, NULL, '2026-03-14 22:10:34', 50);
INSERT INTO `sys_oper_log` VALUES (272, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"18bde580d2f64bc399fa6aed43efabe9.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=18bde580d2f64bc399fa6aed43efabe9.jpg\"}', 0, NULL, '2026-03-14 22:10:52', 49);
INSERT INTO `sys_oper_log` VALUES (273, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"9bbc7fc3df7b4a0c8caa94d9ddd7c23b.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=9bbc7fc3df7b4a0c8caa94d9ddd7c23b.jpg\"}', 0, NULL, '2026-03-14 22:22:27', 407);
INSERT INTO `sys_oper_log` VALUES (274, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"76086c74354044a4b70c8aa323b38ec2.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=76086c74354044a4b70c8aa323b38ec2.jpg\"}', 0, NULL, '2026-03-14 22:22:42', 62);
INSERT INTO `sys_oper_log` VALUES (275, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"5300636f023743d4a8e532a72af2d9da.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=5300636f023743d4a8e532a72af2d9da.jpg\"}', 0, NULL, '2026-03-14 22:22:51', 43);
INSERT INTO `sys_oper_log` VALUES (276, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"4926e23127214dbd96e6885a839adc4c.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=4926e23127214dbd96e6885a839adc4c.jpg\"}', 0, NULL, '2026-03-14 22:22:55', 35);
INSERT INTO `sys_oper_log` VALUES (277, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"bbc4f580782c40edbc048f8b2a62ad54.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=bbc4f580782c40edbc048f8b2a62ad54.jpg\"}', 0, NULL, '2026-03-14 22:23:23', 65);
INSERT INTO `sys_oper_log` VALUES (278, '用户管理', 2, 'com.gymsys.web.controller.system.SysUserController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/user', '127.0.0.1', '内网IP', '{\"admin\":false,\"avatar\":\"\",\"createBy\":\"admin\",\"createTime\":\"2026-03-04 20:50:28\",\"delFlag\":\"0\",\"email\":\"\",\"loginDate\":\"2026-03-14 22:08:54\",\"loginIp\":\"127.0.0.1\",\"nickName\":\"boss\",\"params\":{},\"phonenumber\":\"\",\"postIds\":[],\"roleIds\":[101],\"roles\":[{\"admin\":false,\"dataScope\":\"1\",\"deptCheckStrictly\":false,\"flag\":false,\"menuCheckStrictly\":false,\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\"}],\"sex\":\"0\",\"status\":\"0\",\"updateBy\":\"admin\",\"userId\":102,\"userName\":\"boss\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 22:28:36', 101);
INSERT INTO `sys_oper_log` VALUES (279, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,2001,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 22:28:53', 85);
INSERT INTO `sys_oper_log` VALUES (280, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"439e258725e143699daaf22a55fd410e.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=439e258725e143699daaf22a55fd410e.jpg\"}', 0, NULL, '2026-03-14 22:31:25', 96);
INSERT INTO `sys_oper_log` VALUES (281, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"d57d6ebcb55a42cb8d3bec9737007434.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=d57d6ebcb55a42cb8d3bec9737007434.jpg\"}', 0, NULL, '2026-03-14 22:41:35', 442);
INSERT INTO `sys_oper_log` VALUES (282, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'boss', NULL, '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[2001,1,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"boss\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 22:56:10', 160);
INSERT INTO `sys_oper_log` VALUES (283, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,2001,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,2000,2002,2020,2021,2022,2023,2003,2024,2025,2026,2004,2027,2028,2029,2030,2005,2006,2031,2007,2032,2008,2033,2009,2034,2010,2035,2036,2037,2011,2012,2038,2013,2039,2014,2040,2015,2041,2042],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 22:56:37', 61);
INSERT INTO `sys_oper_log` VALUES (284, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"ad4b8859f2e647cbb57a1dbec165453f.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=ad4b8859f2e647cbb57a1dbec165453f.jpg\"}', 0, NULL, '2026-03-14 22:57:04', 64);
INSERT INTO `sys_oper_log` VALUES (285, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'boss', NULL, '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1026,\"courtName\":\"1\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":10,\"sortOrder\":1,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"},{\"courtId\":1027,\"courtName\":\"2\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":20,\"sortOrder\":2,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"images\":\"\",\"intro\":\"\",\"minPrice\":10,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":10,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"boss\",\"venueId\":115,\"venueName\":\"test2\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 23:01:43', 63);
INSERT INTO `sys_oper_log` VALUES (286, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"ce54996d12d84ed8a65a201b15b2e533.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=ce54996d12d84ed8a65a201b15b2e533.jpg\"}', 0, NULL, '2026-03-14 23:01:50', 71);
INSERT INTO `sys_oper_log` VALUES (287, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'boss', NULL, '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1026,\"courtName\":\"1\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":10,\"sortOrder\":1,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"},{\"courtId\":1027,\"courtName\":\"2\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":20,\"sortOrder\":2,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"images\":\"/common/display/minio?name=ce54996d12d84ed8a65a201b15b2e533.jpg\",\"intro\":\"\",\"minPrice\":10,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":10,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"boss\",\"updateTime\":\"2026-03-14 23:01:43\",\"venueId\":115,\"venueName\":\"test2\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 23:01:51', 50);
INSERT INTO `sys_oper_log` VALUES (288, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'boss', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"49f1bb45698341a3912529decbc07947.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=49f1bb45698341a3912529decbc07947.jpg\"}', 0, NULL, '2026-03-14 23:02:26', 61);
INSERT INTO `sys_oper_log` VALUES (289, '场馆管理', 2, 'com.gymsys.web.controller.gym.GymVenueController.edit()', 'PUT', 1, 'boss', NULL, '/gym/venue', '127.0.0.1', '内网IP', '{\"address\":\"\",\"closeTime\":\"22:00\",\"courtCount\":2,\"courts\":[{\"courtId\":1026,\"courtName\":\"1\",\"courtNumber\":\"1\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":10,\"sortOrder\":1,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"},{\"courtId\":1027,\"courtName\":\"2\",\"courtNumber\":\"2\",\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"params\":{},\"priceDefault\":20,\"sortOrder\":2,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"venueId\":115,\"venueName\":\"test2\"}],\"createBy\":\"admin\",\"createTime\":\"2026-03-03 00:25:47\",\"delFlag\":\"0\",\"images\":\"/common/display/minio?name=ce54996d12d84ed8a65a201b15b2e533.jpg,/common/display/minio?name=49f1bb45698341a3912529decbc07947.jpg\",\"intro\":\"\",\"minPrice\":10,\"openTime\":\"09:00\",\"params\":{},\"phone\":\"\",\"priceDefault\":10,\"sportTypeId\":102,\"sportTypeName\":\"网球\",\"status\":\"0\",\"tags\":\"\",\"updateBy\":\"boss\",\"updateTime\":\"2026-03-14 23:01:51\",\"venueId\":115,\"venueName\":\"test2\",\"venueType\":1} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-14 23:02:28', 48);
INSERT INTO `sys_oper_log` VALUES (290, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":50,\"bookingDate\":\"2026-03-16\",\"bookingId\":10033,\"bookingNo\":\"2026031564757\",\"checkInCode\":\"X37NUF\",\"courtId\":1001,\"endTime\":\"09:00\",\"params\":{},\"payExpireTime\":\"2026-03-15 14:38:08\",\"startTime\":\"08:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":100} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026031564757\",\"code\":200,\"bookingId\":10033,\"checkInCode\":\"X37NUF\"}', 0, NULL, '2026-03-15 14:23:09', 156);
INSERT INTO `sys_oper_log` VALUES (291, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10033', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-15 14:23:52', 18);
INSERT INTO `sys_oper_log` VALUES (292, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:36:07', 31);
INSERT INTO `sys_oper_log` VALUES (293, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:36:07', 9);
INSERT INTO `sys_oper_log` VALUES (294, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:36:15', 4);
INSERT INTO `sys_oper_log` VALUES (295, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:36:15', 3);
INSERT INTO `sys_oper_log` VALUES (296, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:43:15', 255);
INSERT INTO `sys_oper_log` VALUES (297, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:43:15', 4);
INSERT INTO `sys_oper_log` VALUES (298, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:43:26', 5);
INSERT INTO `sys_oper_log` VALUES (299, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', NULL, 1, 'The difference between the request time and the server\'s time is too large.', '2026-03-15 14:43:26', 4);
INSERT INTO `sys_oper_log` VALUES (300, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"a06fac7d291e48ce824f4482d0f7f87c.jpg\",\"code\":200,\"url\":\"/common/display/minio?name=a06fac7d291e48ce824f4482d0f7f87c.jpg\"}', 0, NULL, '2026-03-15 14:51:05', 50);
INSERT INTO `sys_oper_log` VALUES (301, '媒体文件上传', 1, 'com.gymsys.web.controller.gym.GymVideoController.uploadMedia()', 'POST', 1, 'zhougf', NULL, '/gym/video/uploadMedia', '127.0.0.1', '内网IP', '', '{\"msg\":\"上传成功\",\"fileName\":\"1c242d9cda514c48945bce9f711ccdf4.mp4\",\"code\":200,\"url\":\"/common/display/minio?name=1c242d9cda514c48945bce9f711ccdf4.mp4\"}', 0, NULL, '2026-03-15 14:51:05', 561);
INSERT INTO `sys_oper_log` VALUES (302, '教学视频', 1, 'com.gymsys.web.controller.gym.GymVideoController.upload()', 'POST', 1, 'zhougf', NULL, '/gym/video/upload', '127.0.0.1', '内网IP', '{\"authorId\":101,\"authorName\":\"zhougf\",\"category\":\"游泳\",\"coverUrl\":\"/common/display/minio?name=a06fac7d291e48ce824f4482d0f7f87c.jpg\",\"createBy\":\"zhougf\",\"createTime\":\"2026-03-15 14:51:05\",\"description\":\"sdasf\",\"duration\":\"00:38\",\"params\":{},\"status\":0,\"title\":\"2131zgf\",\"videoId\":104,\"videoUrl\":\"/common/display/minio?name=1c242d9cda514c48945bce9f711ccdf4.mp4\",\"views\":0} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 14:51:05', 23);
INSERT INTO `sys_oper_log` VALUES (303, '预约核销', 2, 'com.gymsys.web.controller.gym.GymBookingController.checkIn()', 'PUT', 1, 'boss', NULL, '/gym/booking/checkIn/10033', '127.0.0.1', '内网IP', '10033 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 14:59:47', 12);
INSERT INTO `sys_oper_log` VALUES (304, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":10,\"bookingDate\":\"2026-03-15\",\"bookingId\":10034,\"bookingNo\":\"2026031587466\",\"checkInCode\":\"673SNG\",\"courtId\":1026,\"endTime\":\"22:00\",\"params\":{},\"payExpireTime\":\"2026-03-15 15:27:42\",\"startTime\":\"21:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":115} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026031587466\",\"code\":200,\"bookingId\":10034,\"checkInCode\":\"673SNG\"}', 0, NULL, '2026-03-15 15:12:42', 337);
INSERT INTO `sys_oper_log` VALUES (305, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10034', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-15 15:12:48', 20);
INSERT INTO `sys_oper_log` VALUES (306, '参数管理', 2, 'com.gymsys.web.controller.system.SysConfigController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/config', '127.0.0.1', '内网IP', '{\"configId\":100,\"configKey\":\"gym.booking.strict_verify\",\"configName\":\"预约核销严格模式开关\",\"configType\":\"Y\",\"configValue\":\"true\",\"createBy\":\"admin\",\"createTime\":\"2026-03-15 15:16:39\",\"params\":{},\"remark\":\"是否开启核销时间窗口限制（前后30分钟）\",\"updateBy\":\"admin\",\"updateTime\":\"2026-03-15 15:16:39\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:17:30', 20);
INSERT INTO `sys_oper_log` VALUES (307, '角色管理', 2, 'com.gymsys.web.controller.system.SysRoleController.edit()', 'PUT', 1, 'admin', '研发部门', '/system/role', '127.0.0.1', '内网IP', '{\"admin\":false,\"createTime\":\"2026-03-04 20:49:32\",\"dataScope\":\"1\",\"delFlag\":\"0\",\"deptCheckStrictly\":true,\"flag\":false,\"menuCheckStrictly\":true,\"menuIds\":[1,2001,100,1000,1001,1002,1003,1004,1005,1006,101,1007,1008,1009,1010,1011,106,1030,1031,1032,1033,1034,2000,2002,2020,2021,2022,2023,2003,2024,2025,2026,2004,2027,2028,2029,2030,2005,2006,2031,2007,2032,2008,2033,2009,2034,2010,2035,2036,2037,2011,2012,2038,2013,2039,2014,2040,2015,2041,2042],\"params\":{},\"roleId\":101,\"roleKey\":\"boss\",\"roleName\":\"boss\",\"roleSort\":1,\"status\":\"0\",\"updateBy\":\"admin\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:18:24', 41);
INSERT INTO `sys_oper_log` VALUES (308, '参数管理', 9, 'com.gymsys.web.controller.system.SysConfigController.refreshCache()', 'DELETE', 1, 'boss', NULL, '/system/config/refreshCache', '127.0.0.1', '内网IP', '', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:18:42', 17);
INSERT INTO `sys_oper_log` VALUES (309, '参数管理', 2, 'com.gymsys.web.controller.system.SysConfigController.edit()', 'PUT', 1, 'boss', NULL, '/system/config', '127.0.0.1', '内网IP', '{\"configId\":100,\"configKey\":\"gym.booking.strict_verify\",\"configName\":\"预约核销严格模式开关\",\"configType\":\"Y\",\"configValue\":\"false\",\"createBy\":\"admin\",\"createTime\":\"2026-03-15 15:16:39\",\"params\":{},\"remark\":\"是否开启核销时间窗口限制（前后30分钟）\",\"updateBy\":\"boss\",\"updateTime\":\"2026-03-15 15:17:30\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:18:52', 15);
INSERT INTO `sys_oper_log` VALUES (310, '预约核销', 2, 'com.gymsys.web.controller.gym.GymBookingController.checkIn()', 'PUT', 1, 'boss', NULL, '/gym/booking/checkIn/10034', '127.0.0.1', '内网IP', '10034 ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:19:02', 13);
INSERT INTO `sys_oper_log` VALUES (311, '创建预约', 1, 'com.gymsys.web.controller.gym.GymBookingController.create()', 'POST', 1, 'zhougf', NULL, '/gym/booking', '127.0.0.1', '内网IP', '{\"amount\":10,\"bookingDate\":\"2026-03-16\",\"bookingId\":10035,\"bookingNo\":\"2026031593116\",\"checkInCode\":\"TQTXQS\",\"courtId\":1026,\"endTime\":\"12:00\",\"params\":{},\"payExpireTime\":\"2026-03-15 15:34:19\",\"startTime\":\"11:00\",\"status\":0,\"userId\":101,\"userPhone\":\"13322245555\",\"venueId\":115} ', '{\"msg\":\"预约成功\",\"bookingNo\":\"2026031593116\",\"code\":200,\"bookingId\":10035,\"checkInCode\":\"TQTXQS\"}', 0, NULL, '2026-03-15 15:19:19', 125);
INSERT INTO `sys_oper_log` VALUES (312, '订单支付', 2, 'com.gymsys.web.controller.gym.GymBookingController.pay()', 'PUT', 1, 'zhougf', NULL, '/gym/booking/pay/10035', '127.0.0.1', '内网IP', '{\"payType\":\"0\"}', '{\"msg\":\"支付成功\",\"code\":200}', 0, NULL, '2026-03-15 15:19:25', 9);
INSERT INTO `sys_oper_log` VALUES (313, '参数管理', 2, 'com.gymsys.web.controller.system.SysConfigController.edit()', 'PUT', 1, 'boss', NULL, '/system/config', '127.0.0.1', '内网IP', '{\"configId\":100,\"configKey\":\"gym.booking.strict_verify\",\"configName\":\"预约核销严格模式开关\",\"configType\":\"Y\",\"configValue\":\"true\",\"createBy\":\"admin\",\"createTime\":\"2026-03-15 15:16:39\",\"params\":{},\"remark\":\"是否开启核销时间窗口限制（前后30分钟）\",\"updateBy\":\"boss\",\"updateTime\":\"2026-03-15 15:18:52\"} ', '{\"msg\":\"操作成功\",\"code\":200}', 0, NULL, '2026-03-15 15:19:43', 15);

-- ----------------------------
-- Table structure for sys_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_post`;
CREATE TABLE `sys_post`  (
  `post_id` bigint NOT NULL AUTO_INCREMENT COMMENT '岗位ID',
  `post_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '岗位编码',
  `post_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '岗位名称',
  `post_sort` int NOT NULL COMMENT '显示顺序',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`post_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '岗位信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_post
-- ----------------------------
INSERT INTO `sys_post` VALUES (1, 'ceo', '董事长', 1, '0', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_post` VALUES (2, 'se', '项目经理', 2, '0', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_post` VALUES (3, 'hr', '人力资源', 3, '0', 'admin', '2026-02-14 16:15:37', '', NULL, '');
INSERT INTO `sys_post` VALUES (4, 'user', '普通员工', 4, '0', 'admin', '2026-02-14 16:15:37', '', NULL, '');

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `role_id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色名称',
  `role_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色权限字符串',
  `role_sort` int NOT NULL COMMENT '显示顺序',
  `data_scope` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限）',
  `menu_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT '菜单树选择项是否关联显示',
  `dept_check_strictly` tinyint(1) NULL DEFAULT 1 COMMENT '部门树选择项是否关联显示',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`role_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 102 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES (1, '超级管理员', 'admin', 1, '1', 1, 1, '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '超级管理员');
INSERT INTO `sys_role` VALUES (2, '普通角色', 'common', 2, '2', 1, 1, '0', '0', 'admin', '2026-02-14 16:15:37', '', NULL, '普通角色');
INSERT INTO `sys_role` VALUES (100, '普通用户', 'user', 3, '1', 1, 1, '0', '0', 'admin', '2026-02-16 18:33:47', '', NULL, '前台普通用户，仅访问用户端');
INSERT INTO `sys_role` VALUES (101, 'boss', 'boss', 1, '1', 1, 1, '0', '0', 'admin', '2026-03-04 20:49:32', 'admin', '2026-03-15 15:18:24', NULL);

-- ----------------------------
-- Table structure for sys_role_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_dept`;
CREATE TABLE `sys_role_dept`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `dept_id` bigint NOT NULL COMMENT '部门ID',
  PRIMARY KEY (`role_id`, `dept_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色和部门关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role_dept
-- ----------------------------
INSERT INTO `sys_role_dept` VALUES (2, 100);
INSERT INTO `sys_role_dept` VALUES (2, 101);
INSERT INTO `sys_role_dept` VALUES (2, 105);

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`role_id`, `menu_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色和菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------
INSERT INTO `sys_role_menu` VALUES (1, 2005);
INSERT INTO `sys_role_menu` VALUES (1, 2006);
INSERT INTO `sys_role_menu` VALUES (1, 2007);
INSERT INTO `sys_role_menu` VALUES (1, 2008);
INSERT INTO `sys_role_menu` VALUES (1, 2009);
INSERT INTO `sys_role_menu` VALUES (1, 2010);
INSERT INTO `sys_role_menu` VALUES (2, 1);
INSERT INTO `sys_role_menu` VALUES (2, 2);
INSERT INTO `sys_role_menu` VALUES (2, 3);
INSERT INTO `sys_role_menu` VALUES (2, 4);
INSERT INTO `sys_role_menu` VALUES (2, 100);
INSERT INTO `sys_role_menu` VALUES (2, 101);
INSERT INTO `sys_role_menu` VALUES (2, 102);
INSERT INTO `sys_role_menu` VALUES (2, 103);
INSERT INTO `sys_role_menu` VALUES (2, 104);
INSERT INTO `sys_role_menu` VALUES (2, 105);
INSERT INTO `sys_role_menu` VALUES (2, 106);
INSERT INTO `sys_role_menu` VALUES (2, 107);
INSERT INTO `sys_role_menu` VALUES (2, 108);
INSERT INTO `sys_role_menu` VALUES (2, 109);
INSERT INTO `sys_role_menu` VALUES (2, 110);
INSERT INTO `sys_role_menu` VALUES (2, 111);
INSERT INTO `sys_role_menu` VALUES (2, 112);
INSERT INTO `sys_role_menu` VALUES (2, 113);
INSERT INTO `sys_role_menu` VALUES (2, 114);
INSERT INTO `sys_role_menu` VALUES (2, 115);
INSERT INTO `sys_role_menu` VALUES (2, 116);
INSERT INTO `sys_role_menu` VALUES (2, 117);
INSERT INTO `sys_role_menu` VALUES (2, 500);
INSERT INTO `sys_role_menu` VALUES (2, 501);
INSERT INTO `sys_role_menu` VALUES (2, 1000);
INSERT INTO `sys_role_menu` VALUES (2, 1001);
INSERT INTO `sys_role_menu` VALUES (2, 1002);
INSERT INTO `sys_role_menu` VALUES (2, 1003);
INSERT INTO `sys_role_menu` VALUES (2, 1004);
INSERT INTO `sys_role_menu` VALUES (2, 1005);
INSERT INTO `sys_role_menu` VALUES (2, 1006);
INSERT INTO `sys_role_menu` VALUES (2, 1007);
INSERT INTO `sys_role_menu` VALUES (2, 1008);
INSERT INTO `sys_role_menu` VALUES (2, 1009);
INSERT INTO `sys_role_menu` VALUES (2, 1010);
INSERT INTO `sys_role_menu` VALUES (2, 1011);
INSERT INTO `sys_role_menu` VALUES (2, 1012);
INSERT INTO `sys_role_menu` VALUES (2, 1013);
INSERT INTO `sys_role_menu` VALUES (2, 1014);
INSERT INTO `sys_role_menu` VALUES (2, 1015);
INSERT INTO `sys_role_menu` VALUES (2, 1016);
INSERT INTO `sys_role_menu` VALUES (2, 1017);
INSERT INTO `sys_role_menu` VALUES (2, 1018);
INSERT INTO `sys_role_menu` VALUES (2, 1019);
INSERT INTO `sys_role_menu` VALUES (2, 1020);
INSERT INTO `sys_role_menu` VALUES (2, 1021);
INSERT INTO `sys_role_menu` VALUES (2, 1022);
INSERT INTO `sys_role_menu` VALUES (2, 1023);
INSERT INTO `sys_role_menu` VALUES (2, 1024);
INSERT INTO `sys_role_menu` VALUES (2, 1025);
INSERT INTO `sys_role_menu` VALUES (2, 1026);
INSERT INTO `sys_role_menu` VALUES (2, 1027);
INSERT INTO `sys_role_menu` VALUES (2, 1028);
INSERT INTO `sys_role_menu` VALUES (2, 1029);
INSERT INTO `sys_role_menu` VALUES (2, 1030);
INSERT INTO `sys_role_menu` VALUES (2, 1031);
INSERT INTO `sys_role_menu` VALUES (2, 1032);
INSERT INTO `sys_role_menu` VALUES (2, 1033);
INSERT INTO `sys_role_menu` VALUES (2, 1034);
INSERT INTO `sys_role_menu` VALUES (2, 1035);
INSERT INTO `sys_role_menu` VALUES (2, 1036);
INSERT INTO `sys_role_menu` VALUES (2, 1037);
INSERT INTO `sys_role_menu` VALUES (2, 1038);
INSERT INTO `sys_role_menu` VALUES (2, 1039);
INSERT INTO `sys_role_menu` VALUES (2, 1040);
INSERT INTO `sys_role_menu` VALUES (2, 1041);
INSERT INTO `sys_role_menu` VALUES (2, 1042);
INSERT INTO `sys_role_menu` VALUES (2, 1043);
INSERT INTO `sys_role_menu` VALUES (2, 1044);
INSERT INTO `sys_role_menu` VALUES (2, 1045);
INSERT INTO `sys_role_menu` VALUES (2, 1046);
INSERT INTO `sys_role_menu` VALUES (2, 1047);
INSERT INTO `sys_role_menu` VALUES (2, 1048);
INSERT INTO `sys_role_menu` VALUES (2, 1049);
INSERT INTO `sys_role_menu` VALUES (2, 1050);
INSERT INTO `sys_role_menu` VALUES (2, 1051);
INSERT INTO `sys_role_menu` VALUES (2, 1052);
INSERT INTO `sys_role_menu` VALUES (2, 1053);
INSERT INTO `sys_role_menu` VALUES (2, 1054);
INSERT INTO `sys_role_menu` VALUES (2, 1055);
INSERT INTO `sys_role_menu` VALUES (2, 1056);
INSERT INTO `sys_role_menu` VALUES (2, 1057);
INSERT INTO `sys_role_menu` VALUES (2, 1058);
INSERT INTO `sys_role_menu` VALUES (2, 1059);
INSERT INTO `sys_role_menu` VALUES (2, 1060);
INSERT INTO `sys_role_menu` VALUES (2, 2010);
INSERT INTO `sys_role_menu` VALUES (101, 1);
INSERT INTO `sys_role_menu` VALUES (101, 100);
INSERT INTO `sys_role_menu` VALUES (101, 101);
INSERT INTO `sys_role_menu` VALUES (101, 106);
INSERT INTO `sys_role_menu` VALUES (101, 1000);
INSERT INTO `sys_role_menu` VALUES (101, 1001);
INSERT INTO `sys_role_menu` VALUES (101, 1002);
INSERT INTO `sys_role_menu` VALUES (101, 1003);
INSERT INTO `sys_role_menu` VALUES (101, 1004);
INSERT INTO `sys_role_menu` VALUES (101, 1005);
INSERT INTO `sys_role_menu` VALUES (101, 1006);
INSERT INTO `sys_role_menu` VALUES (101, 1007);
INSERT INTO `sys_role_menu` VALUES (101, 1008);
INSERT INTO `sys_role_menu` VALUES (101, 1009);
INSERT INTO `sys_role_menu` VALUES (101, 1010);
INSERT INTO `sys_role_menu` VALUES (101, 1011);
INSERT INTO `sys_role_menu` VALUES (101, 1030);
INSERT INTO `sys_role_menu` VALUES (101, 1031);
INSERT INTO `sys_role_menu` VALUES (101, 1032);
INSERT INTO `sys_role_menu` VALUES (101, 1033);
INSERT INTO `sys_role_menu` VALUES (101, 1034);
INSERT INTO `sys_role_menu` VALUES (101, 2000);
INSERT INTO `sys_role_menu` VALUES (101, 2001);
INSERT INTO `sys_role_menu` VALUES (101, 2002);
INSERT INTO `sys_role_menu` VALUES (101, 2003);
INSERT INTO `sys_role_menu` VALUES (101, 2004);
INSERT INTO `sys_role_menu` VALUES (101, 2005);
INSERT INTO `sys_role_menu` VALUES (101, 2006);
INSERT INTO `sys_role_menu` VALUES (101, 2007);
INSERT INTO `sys_role_menu` VALUES (101, 2008);
INSERT INTO `sys_role_menu` VALUES (101, 2009);
INSERT INTO `sys_role_menu` VALUES (101, 2010);
INSERT INTO `sys_role_menu` VALUES (101, 2011);
INSERT INTO `sys_role_menu` VALUES (101, 2012);
INSERT INTO `sys_role_menu` VALUES (101, 2013);
INSERT INTO `sys_role_menu` VALUES (101, 2014);
INSERT INTO `sys_role_menu` VALUES (101, 2015);
INSERT INTO `sys_role_menu` VALUES (101, 2020);
INSERT INTO `sys_role_menu` VALUES (101, 2021);
INSERT INTO `sys_role_menu` VALUES (101, 2022);
INSERT INTO `sys_role_menu` VALUES (101, 2023);
INSERT INTO `sys_role_menu` VALUES (101, 2024);
INSERT INTO `sys_role_menu` VALUES (101, 2025);
INSERT INTO `sys_role_menu` VALUES (101, 2026);
INSERT INTO `sys_role_menu` VALUES (101, 2027);
INSERT INTO `sys_role_menu` VALUES (101, 2028);
INSERT INTO `sys_role_menu` VALUES (101, 2029);
INSERT INTO `sys_role_menu` VALUES (101, 2030);
INSERT INTO `sys_role_menu` VALUES (101, 2031);
INSERT INTO `sys_role_menu` VALUES (101, 2032);
INSERT INTO `sys_role_menu` VALUES (101, 2033);
INSERT INTO `sys_role_menu` VALUES (101, 2034);
INSERT INTO `sys_role_menu` VALUES (101, 2035);
INSERT INTO `sys_role_menu` VALUES (101, 2036);
INSERT INTO `sys_role_menu` VALUES (101, 2037);
INSERT INTO `sys_role_menu` VALUES (101, 2038);
INSERT INTO `sys_role_menu` VALUES (101, 2039);
INSERT INTO `sys_role_menu` VALUES (101, 2040);
INSERT INTO `sys_role_menu` VALUES (101, 2041);
INSERT INTO `sys_role_menu` VALUES (101, 2042);

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `user_id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `dept_id` bigint NULL DEFAULT NULL COMMENT '部门ID',
  `user_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户账号',
  `nick_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户昵称',
  `user_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '00' COMMENT '用户类型（00系统用户）',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '用户邮箱',
  `phonenumber` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '手机号码',
  `sex` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '用户性别（0男 1女 2未知）',
  `avatar` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '头像地址',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '密码',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '账号状态（0正常 1停用）',
  `del_flag` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `login_ip` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '最后登录IP',
  `login_date` datetime NULL DEFAULT NULL COMMENT '最后登录时间',
  `pwd_update_date` datetime NULL DEFAULT NULL COMMENT '密码最后更新时间',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 103 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 103, 'admin', '超级', '00', 'ry@163.com', '15888888888', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-03-15 15:13:22', '2026-02-14 16:15:37', 'admin', '2026-02-14 16:15:37', '', NULL, '管理员');
INSERT INTO `sys_user` VALUES (2, 105, 'ry', '一般', '00', 'ry@qq.com', '15666666666', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-02-14 16:15:37', '2026-02-14 16:15:37', 'admin', '2026-02-14 16:15:37', '', NULL, '测试员');
INSERT INTO `sys_user` VALUES (100, NULL, 'testuser', '普通用户张三', '00', 'test@test.com', '13800138001', '0', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-02-23 11:56:29', NULL, 'admin', '2026-02-16 18:33:47', '', NULL, '测试普通用户');
INSERT INTO `sys_user` VALUES (101, NULL, 'zhougf', 'zhougf', '00', '255634884@qq.com', '13322245555', '1', '/profile/avatar/2026/03/08/dc25778f94d34e39be03e0c18eff5779.jpg', '$2a$10$BpYEql2O60tzt6QZvWgqyezJY2dEkD1eREER42F2fQ/nsX5dP6RYG', '0', '0', '127.0.0.1', '2026-03-15 14:50:43', '2026-03-14 19:29:40', '', '2026-02-23 11:00:37', 'zhougf', '2026-03-14 21:38:50', NULL);
INSERT INTO `sys_user` VALUES (102, NULL, 'boss', 'boss', '00', '', '', '0', '', '$2a$10$xJN7NQdcRqDbGzCkFo48bOUh/wUq7Y5ob2raL1r9DjhjvRjcIuat2', '0', '0', '127.0.0.1', '2026-03-15 14:51:39', NULL, 'admin', '2026-03-04 20:50:28', 'admin', '2026-03-14 22:28:36', NULL);

-- ----------------------------
-- Table structure for sys_user_post
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_post`;
CREATE TABLE `sys_user_post`  (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `post_id` bigint NOT NULL COMMENT '岗位ID',
  PRIMARY KEY (`user_id`, `post_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户与岗位关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user_post
-- ----------------------------
INSERT INTO `sys_user_post` VALUES (1, 1);
INSERT INTO `sys_user_post` VALUES (2, 2);

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`user_id`, `role_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户和角色关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------
INSERT INTO `sys_user_role` VALUES (1, 1);
INSERT INTO `sys_user_role` VALUES (2, 2);
INSERT INTO `sys_user_role` VALUES (100, 100);
INSERT INTO `sys_user_role` VALUES (101, 100);
INSERT INTO `sys_user_role` VALUES (102, 101);

SET FOREIGN_KEY_CHECKS = 1;
