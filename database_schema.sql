-- =====================================================
-- 任务协作系统数据库设计
-- Database: task_collaboration
-- Author: AI Assistant
-- Date: 2024-03-10
-- Description: 基于任务协作H5项目的业务逻辑设计
-- =====================================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS `task_collaboration` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `task_collaboration`;

-- =====================================================
-- 第一部分：系统管理模块 (sys_ 前缀)
-- =====================================================

-- ---------------------------------------------------
-- 1. 系统用户表 (管理员)
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_admin`;
CREATE TABLE `sys_admin` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `username` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '密码(加密存储)',
    `salt` CHAR(8) NOT NULL DEFAULT '' COMMENT '密码盐',
    `nickname` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '昵称',
    `avatar` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '头像URL',
    `email` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '邮箱',
    `phone` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '手机号',
    `gender` TINYINT NOT NULL DEFAULT 0 COMMENT '性别: 0-未知 1-男 2-女',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `is_super` TINYINT NOT NULL DEFAULT 0 COMMENT '是否超级管理员: 2-否 1-是',
    `last_login_ip` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '最后登录IP',
    `last_login_time` DATETIME NOT NULL DEFAULT '0000-00-00 00:00:00' COMMENT '最后登录时间',
    `login_fail` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '登录失败次数',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY `idx_phone` (`phone`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统用户表';

-- ---------------------------------------------------
-- 2. 角色表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `role_name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '角色名称',
    `role_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '角色编码',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_role_code` (`role_code`),
    KEY `idx_status` (`status`),
    KEY `idx_sort` (`sort`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色表';

-- ---------------------------------------------------
-- 3. 用户角色关联表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_admin_role`;
CREATE TABLE `sys_admin_role` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `admin_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '管理员ID',
    `role_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '角色ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_admin_role` (`admin_id`, `role_id`),
    KEY `idx_admin_id` (`admin_id`),
    KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联表';

-- ---------------------------------------------------
-- 4. 菜单表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_menu`;
-- CREATE TABLE `sys_menu` (
--     `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
--     `parent_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '父菜单ID',
--     `menu_name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '菜单名称',
--     `menu_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '菜单编码',
--     `menu_type` TINYINT NOT NULL DEFAULT 1 COMMENT '菜单类型: 1-目录 2-菜单 3-按钮',
--     `route_path` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '路由路径',
--     `component` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '组件路径',
--     `permission` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '权限标识',
--     `icon` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '图标',
--     `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
--     `visible` TINYINT NOT NULL DEFAULT 1 COMMENT '是否可见: 0-隐藏 1-显示',
--     `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用 1-启用',
--     `is_external` TINYINT NOT NULL DEFAULT 0 COMMENT '是否外链: 0-否 1-是',
--     `is_cached` TINYINT NOT NULL DEFAULT 0 COMMENT '是否缓存: 0-否 1-是',
--     `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
--     `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
--     `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
--     `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
--     `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
--     `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
--     PRIMARY KEY (`id`),
--     KEY `idx_parent_id` (`parent_id`),
--     KEY `idx_menu_type` (`menu_type`),
--     KEY `idx_status` (`status`),
--     KEY `idx_sort` (`sort`),
--     KEY `idx_deleted_at` (`deleted_at`)
-- ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='菜单表';

CREATE TABLE `sys_menu` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `pid` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '上级ID',
  `name` varchar(128) NOT NULL DEFAULT '' COMMENT '菜单名',
  `title` varchar(64) NOT NULL DEFAULT '' COMMENT '标题',
  `icon` varchar(64) NOT NULL DEFAULT '' COMMENT '图标',
  `path` varchar(128) NOT NULL DEFAULT '' COMMENT '路径',
  `component` varchar(128) NOT NULL DEFAULT '' COMMENT '视图文件路径',
  `auth_code` varchar(128) NOT NULL DEFAULT '' COMMENT '权限标识',
  `type` char(16) NOT NULL DEFAULT '' COMMENT '类型 catalog:目录,menu:菜单,embedded:内嵌Iframe,link:外链页面,button:按钮',
  `active_icon` varchar(64) NOT NULL DEFAULT '' COMMENT '激活时显示的图标',
  `active_path` varchar(128) NOT NULL DEFAULT '' COMMENT '作为路由时，需要激活的菜单的Path',
  `affix_tab` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否固定在标签栏',
  `affix_tab_order` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '在标签栏固定的顺序',
  `badge` varchar(32) NOT NULL DEFAULT '' COMMENT '徽标内容(当徽标类型为normal时有效)',
  `badge_type` char(10) NOT NULL DEFAULT '' COMMENT '徽标类型：dot, normal',
  `badge_variants` varchar(16) NOT NULL DEFAULT '' COMMENT '徽标样式：default，destructive，primary，success，warning',
  `hide_children_in_menu` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否在菜单中隐藏下级1是0否',
  `hide_in_breadcrumb` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否在面包屑中隐藏1是0否',
  `hide_in_menu` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否在菜单中隐藏1是0否',
  `hide_in_tab` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否在标签栏中隐藏1是0否',
  `keep_alive` tinyint(1) NOT NULL DEFAULT '0' COMMENT '当前路由是否缓存1是0否',
  `link` varchar(255) NOT NULL DEFAULT '' COMMENT 'type=link时，外链页面的URL，type=embedded时，内嵌Iframe的URL',
  `order` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '排序',
  `level` tinyint(1) NOT NULL DEFAULT '0' COMMENT '层级',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 2禁用',
  `admin_id` int(11) NOT NULL DEFAULT '0' COMMENT '操作人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_name` (`name`) USING BTREE,
	KEY `idx_pid` (`pid`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_order` (`order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC COMMENT='系统菜单表';

-- ---------------------------------------------------
-- 5. 角色菜单关联表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `role_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '角色ID',
    `menu_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '菜单ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_role_menu` (`role_id`, `menu_id`),
    KEY `idx_role_id` (`role_id`),
    KEY `idx_menu_id` (`menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色菜单关联表';

-- ---------------------------------------------------
-- 6. 系统配置表 (可扩展的Key-Value设计)
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `config_group` VARCHAR(50) NOT NULL DEFAULT 'default' COMMENT '配置分组',
    `config_key` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '配置键',
    `config_value` TEXT COMMENT '配置值(支持JSON)',
    `config_name` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '配置名称',
    `config_type` VARCHAR(20) NOT NULL DEFAULT 'string' COMMENT '值类型: string/number/boolean/json/array',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_config_key` (`config_group`, `config_key`),
    KEY `idx_config_group` (`config_group`),
    KEY `idx_status` (`status`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统配置表';

-- ---------------------------------------------------
-- 7. 数据字典表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_dict`;
CREATE TABLE `sys_dict` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `dict_name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '字典名称',
    `dict_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '字典编码',
    `description` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '描述',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_dict_code` (`dict_code`),
    KEY `idx_status` (`status`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据字典表';

-- ---------------------------------------------------
-- 8. 数据字典项表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_dict_item`;
CREATE TABLE `sys_dict_item` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `dict_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '字典ID',
    `item_label` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '字典项标签',
    `item_value` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '字典项值',
    `item_style` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '样式(如颜色)',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_dict_id` (`dict_id`),
    KEY `idx_status` (`status`),
    KEY `idx_sort` (`sort`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据字典项表';

-- ---------------------------------------------------
-- 9. 操作日志表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_operation_log`;
CREATE TABLE `sys_operation_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `module` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '操作模块',
    `operation_type` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '操作类型',
    `operation_desc` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '操作描述',
    `request_method` VARCHAR(10) NOT NULL DEFAULT '' COMMENT '请求方法',
    `request_url` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '请求URL',
    `request_params` TEXT COMMENT '请求参数',
    `response_result` TEXT COMMENT '响应结果',
    `ip` VARCHAR(50) NOT NULL DEFAULT '' COMMENT 'IP地址',
    `location` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '操作地点',
    `user_agent` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '用户代理',
    `operator_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '操作人ID',
    `operator_name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '操作人姓名',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '操作状态: 2-失败 1-成功',
    `error_msg` TEXT COMMENT '错误信息',
    `cost_time` INT NOT NULL DEFAULT 0 COMMENT '耗时(毫秒)',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_module` (`module`),
    KEY `idx_operator_id` (`operator_id`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作日志表';

-- ---------------------------------------------------
-- 10. 登录日志表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_login_log`;
CREATE TABLE `sys_login_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `username` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '用户名',
    `ip` VARCHAR(50) NOT NULL DEFAULT '' COMMENT 'IP地址',
    `location` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '登录地点',
    `browser` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '浏览器',
    `os` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '操作系统',
    `login_type` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '登录类型: password/sms/wechat',
    `login_status` TINYINT NOT NULL DEFAULT 1 COMMENT '登录状态: 2-失败 1-成功',
    `login_msg` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '登录消息',
    `login_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登录时间',
    PRIMARY KEY (`id`),
    KEY `idx_username` (`username`),
    KEY `idx_login_time` (`login_time`),
    KEY `idx_login_status` (`login_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='登录日志表';

-- ---------------------------------------------------
-- 11. 部门表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `sys_dept`;
CREATE TABLE `sys_dept` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `parent_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '父部门ID',
    `dept_name` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '部门名称',
    `dept_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '部门编码',
    `leader` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '负责人',
    `phone` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '联系电话',
    `email` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '邮箱',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_parent_id` (`parent_id`),
    KEY `idx_status` (`status`),
    KEY `idx_sort` (`sort`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='部门表';


-- =====================================================
-- 第二部分：业务模块 (tk_ 前缀)
-- =====================================================

-- ---------------------------------------------------
-- 1. 应用用户表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_user`;
CREATE TABLE `tk_user` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `phone` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '手机号',
    `password` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '密码(加密存储)',
    `salt` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '' COMMENT '密码盐值',
    `nickname` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '昵称',
    `avatar` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '头像URL',
    `email` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '邮箱',
    `gender` TINYINT NOT NULL DEFAULT 0 COMMENT '性别: 0-未知 1-男 2-女',
    `position` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '职位',
    `dept_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '部门ID',
    `wechat_openid` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '微信OpenID',
    `wechat_unionid` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '微信UnionID',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `last_login_ip` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '最后登录IP',
    `last_login_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最后登录时间',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_phone` (`phone`),
    KEY `idx_wechat_openid` (`wechat_openid`),
    KEY `idx_dept_id` (`dept_id`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用用户表';

-- ---------------------------------------------------
-- 2. 用户关系表（员工关系）
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_user_relation`;
CREATE TABLE `tk_user_relation` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用户ID（上级/管理员）',
    `related_user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '关联用户ID（员工）',
    `relation_type` TINYINT NOT NULL DEFAULT 1 COMMENT '关系类型: 1-上下级 2-同事',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_relation` (`user_id`, `related_user_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_related_user_id` (`related_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户关系表';


-- ---------------------------------------------------
-- 4. 项目表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_project`;
CREATE TABLE `tk_project` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `project_name` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '项目名称',
    `project_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '项目编码',
    `description` TEXT COMMENT '项目描述',
    `owner_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '项目负责人ID',
    `start_date` DATE DEFAULT NULL COMMENT '开始日期',
    `end_date` DATE DEFAULT NULL COMMENT '计划结束日期',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1-未开始 2-进行中 3-已完成 4-已暂停',
    `progress` TINYINT NOT NULL DEFAULT 0 COMMENT '完成进度(0-100)',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `creator_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_project_code` (`project_code`),
    KEY `idx_creator_id` (`creator_id`),
    KEY `idx_owner_id` (`owner_id`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='项目表';

-- ---------------------------------------------------
-- 5. 项目成员关联表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_project_member`;
CREATE TABLE `tk_project_member` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `project_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '项目ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用户ID',
    `role` TINYINT NOT NULL DEFAULT 2 COMMENT '角色: 1-项目负责人 2-成员',
    `join_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '加入时间',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_project_user` (`project_id`, `user_id`),
    KEY `idx_project_id` (`project_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='项目成员关联表';

-- ---------------------------------------------------
-- 6. 需求表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_requirement`;
CREATE TABLE `tk_requirement` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `requirement_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '需求名称',
    `requirement_code` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '需求编码',
    `description` VARCHAR(3000) NOT NULL DEFAULT '' COMMENT '需求描述',
    `source_type` TINYINT NOT NULL DEFAULT 1 COMMENT '来源类型: 1-手动创建 2-文件导入',
    `source_file_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '来源文件ID(导入时关联)',
    `source_file_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '来源文件名(导入时记录)',
    `project_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '所属项目ID',
    `priority` TINYINT NOT NULL DEFAULT 2 COMMENT '优先级: 1-低 2-中 3-高 4-紧急',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1-待处理 2-进行中 3-已完成 4-已关闭',
    `start_date` DATE DEFAULT NULL COMMENT '开始日期',
    `end_date` DATE DEFAULT NULL COMMENT '计划结束日期',
    `actual_end_date` DATE DEFAULT NULL COMMENT '实际结束日期',
    `owner_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '负责人ID',
    `task_count` INT NOT NULL DEFAULT 0 COMMENT '关联任务数量',
    `completed_task_count` INT NOT NULL DEFAULT 0 COMMENT '已完成任务数量',
    `progress` TINYINT NOT NULL DEFAULT 0 COMMENT '完成进度(0-100)',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `remark` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '备注',
    `creator_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_requirement_code` (`requirement_code`),
    KEY `idx_creator_id` (`creator_id`),
    KEY `idx_project_id` (`project_id`),
    KEY `idx_owner_id` (`owner_id`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='需求表';

-- ---------------------------------------------------
-- 7. 需求导入记录表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_requirement_import`;
CREATE TABLE `tk_requirement_import` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `requirement_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '需求ID',
    `file_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '导入文件ID',
    `file_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '文件名称',
    `file_path` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '文件路径',
    `file_size` BIGINT NOT NULL DEFAULT 0 COMMENT '文件大小(字节)',
    `total_rows` INT NOT NULL DEFAULT 0 COMMENT '总行数',
    `success_rows` INT NOT NULL DEFAULT 0 COMMENT '成功导入行数',
    `fail_rows` INT NOT NULL DEFAULT 0 COMMENT '失败行数',
    `fail_reason` TEXT COMMENT '失败原因(JSON)',
    `import_status` TINYINT NOT NULL DEFAULT 1 COMMENT '导入状态: 1-进行中 2-成功 3-部分成功 4-失败',
    `import_time` DATETIME DEFAULT NULL COMMENT '导入完成时间',
    `import_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '导入人ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_requirement_id` (`requirement_id`),
    KEY `idx_file_id` (`file_id`),
    KEY `idx_import_by` (`import_by`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='需求导入记录表';

-- ---------------------------------------------------
-- 8. 需求导出记录表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_requirement_export`;
CREATE TABLE `tk_requirement_export` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `requirement_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '需求ID(为空表示导出全部)',
    `export_type` VARCHAR(20) NOT NULL DEFAULT 'excel' COMMENT '导出类型: excel/csv/pdf',
    `file_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '导出文件名',
    `file_path` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '导出文件路径',
    `export_status` TINYINT NOT NULL DEFAULT 1 COMMENT '导出状态: 1-进行中 2-成功 3-失败',
    `export_count` INT NOT NULL DEFAULT 0 COMMENT '导出记录数',
    `export_time` DATETIME DEFAULT NULL COMMENT '导出完成时间',
    `export_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '导出人ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_requirement_id` (`requirement_id`),
    KEY `idx_export_by` (`export_by`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='需求导出记录表';

-- ---------------------------------------------------
-- 9. 任务表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_task`;
CREATE TABLE `tk_task` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `project_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '所属项目ID',
    `owner_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '负责人ID',
    `title` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '任务标题',
    `description` TEXT COMMENT '任务描述',
    `requirement_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '关联需求ID(可选)',
    `import_batch_id` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '导入批次ID(批量导入时生成)',
    `import_row_num` INT NOT NULL DEFAULT 0 COMMENT '导入行号(批量导入时记录)',
    `creator_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建者ID',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1-待处理 2-进行中 3-已完成 4-已取消',
    `priority` TINYINT NOT NULL DEFAULT 2 COMMENT '优先级: 1-低 2-中 3-高 4-紧急',
    `progress` TINYINT NOT NULL DEFAULT 0 COMMENT '进度(0-100)',
    `start_date` DATE DEFAULT NULL COMMENT '开始日期',
    `due_date` DATE DEFAULT NULL COMMENT '截止日期',
    `completed_time` DATETIME DEFAULT NULL COMMENT '完成时间',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_requirement_id` (`requirement_id`),
    KEY `idx_owner_id` (`owner_id`),
    KEY `idx_creator_id` (`creator_id`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务表';

----------------------------------------------------
-- 11. 任务评论表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_task_comment`;
CREATE TABLE `tk_task_comment` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `task_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '任务ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '评论用户ID',
    `parent_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '父评论ID',
    `content` TEXT NOT NULL COMMENT '评论内容',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_task_id` (`task_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_parent_id` (`parent_id`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务评论表';

-- ---------------------------------------------------
-- 12. 任务附件表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_task_attachment`;
CREATE TABLE `tk_task_attachment` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `task_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '任务ID',
    `file_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '文件名称',
    `file_path` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '文件路径',
    `file_size` BIGINT NOT NULL DEFAULT 0 COMMENT '文件大小(字节)',
    `file_type` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '文件类型',
    `uploader_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '上传者ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_task_id` (`task_id`),
    KEY `idx_uploader_id` (`uploader_id`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务附件表';

-- ---------------------------------------------------
-- 13. 任务操作记录表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_task_log`;
CREATE TABLE `tk_task_log` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `task_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '任务ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '操作用户ID',
    `action` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '操作类型: create/update/assign/complete/comment',
    `action_desc` VARCHAR(255) NOT NULL DEFAULT '' COMMENT '操作描述',
    `old_value` TEXT COMMENT '旧值',
    `new_value` TEXT COMMENT '新值',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_task_id` (`task_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务操作记录表';

-- ---------------------------------------------------
-- 14. 消息通知表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_notification`;
CREATE TABLE `tk_notification` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '接收用户ID',
    `title` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '通知标题',
    `content` TEXT NOT NULL COMMENT '通知内容',
    `notification_type` TINYINT NOT NULL DEFAULT 1 COMMENT '通知类型: 1-任务 2-系统 3-分组',
    `is_read` TINYINT NOT NULL DEFAULT 2 COMMENT '是否已读: 2-未读 1-已读',
    `read_time` DATETIME DEFAULT NULL COMMENT '阅读时间',
    `related_type` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '关联类型: task/group/system/requirement',
    `related_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '关联ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_is_read` (`is_read`),
    KEY `idx_notification_type` (`notification_type`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='消息通知表';

-- ---------------------------------------------------
-- 15. 用户反馈表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_feedback`;
CREATE TABLE `tk_feedback` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用户ID',
    `feedback_type` TINYINT NOT NULL DEFAULT 1 COMMENT '反馈类型: 1-功能建议 2-问题反馈 3-其他',
    `content` TEXT NOT NULL COMMENT '反馈内容',
    `images` VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '图片URL(JSON数组)',
    `contact` VARCHAR(100) NOT NULL DEFAULT '' COMMENT '联系方式',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1-待处理 2-处理中 3-已处理',
    `reply` TEXT COMMENT '回复内容',
    `reply_time` DATETIME DEFAULT NULL COMMENT '回复时间',
    `reply_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '回复人ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户反馈表';

-- ---------------------------------------------------
-- 16. 常见问题表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_faq`;
CREATE TABLE `tk_faq` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `question` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '问题',
    `answer` TEXT NOT NULL COMMENT '答案',
    `category` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '分类',
    `sort` INT NOT NULL DEFAULT 0 COMMENT '排序',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 2-禁用 1-启用',
    `view_count` INT NOT NULL DEFAULT 0 COMMENT '查看次数',
    `create_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '创建人',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '更新人',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_category` (`category`),
    KEY `idx_status` (`status`),
    KEY `idx_sort` (`sort`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='常见问题表';

-- ---------------------------------------------------
-- 17. 文件上传记录表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_file`;
CREATE TABLE `tk_file` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `file_name` VARCHAR(200) NOT NULL DEFAULT '' COMMENT '原始文件名',
    `file_path` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '存储路径',
    `file_url` VARCHAR(500) NOT NULL DEFAULT '' COMMENT '访问URL',
    `file_size` BIGINT NOT NULL DEFAULT 0 COMMENT '文件大小(字节)',
    `file_type` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '文件类型(MIME)',
    `storage_type` VARCHAR(20) NOT NULL DEFAULT 'local' COMMENT '存储类型: local/oss/cos',
    `uploader_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '上传者ID',
    `business_type` VARCHAR(50) NOT NULL DEFAULT '' COMMENT '业务类型',
    `business_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '业务ID',
    `requirement_id` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '关联需求ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',
    PRIMARY KEY (`id`),
    KEY `idx_uploader_id` (`uploader_id`),
    KEY `idx_business` (`business_type`, `business_id`),
    KEY `idx_requirement_id` (`requirement_id`),
    KEY `idx_create_time` (`create_time`),
    KEY `idx_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文件上传记录表';

-- ---------------------------------------------------
-- 18. 短信验证码表
-- ---------------------------------------------------
DROP TABLE IF EXISTS `tk_sms_code`;
CREATE TABLE `tk_sms_code` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `phone` VARCHAR(20) NOT NULL DEFAULT '' COMMENT '手机号',
    `code` VARCHAR(10) NOT NULL DEFAULT '' COMMENT '验证码',
    `code_type` TINYINT NOT NULL DEFAULT 1 COMMENT '验证码类型: 1-登录 2-注册 3-找回密码',
    `is_used` TINYINT NOT NULL DEFAULT 2 COMMENT '是否已使用: 2-未使用 1-已使用',
    `expire_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '过期时间',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY `idx_phone` (`phone`),
    KEY `idx_expire_time` (`expire_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='短信验证码表';


-- =====================================================
-- 第三部分：初始化数据
-- =====================================================

-- 初始化超级管理员
INSERT INTO `sys_admin` (`username`, `password`, `nickname`, `is_super`, `status`) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', '超级管理员', 1, 1);
-- 默认密码: admin123

-- 初始化角色
INSERT INTO `sys_role` (`role_name`, `role_code`, `sort`, `status`, `remark`) VALUES
('超级管理员', 'super_admin', 1, 1, '拥有所有权限'),
('系统管理员', 'admin', 2, 1, '系统管理权限'),
('普通用户', 'user', 3, 1, '普通用户权限');

-- 初始化菜单
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (1, 0, 'System', '系统管理', 'carbon:settings', '/system', 'IFrameView', '', 'catalog', '', '', 0, 0, '', 'dot', 'primary', 0, 0, 0, 0, 0, '', 2, 1, 1, 1, '2025-12-19 13:52:25', '2025-12-26 11:52:20');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (2, 1, 'SystemAccount', '账户管理', 'lucide:user', '/system/account', '/system/account/index', '', 'menu', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 2, 2, 1, 1, '2025-12-19 13:58:46', '2025-12-26 12:26:05');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (4, 1, 'systemMenu', '菜单管理', 'lucide:menu', '/system/menu', '/system/menu/index', '', 'menu', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 1, 2, 1, 1, '2025-12-19 14:32:34', '2025-12-26 12:23:00');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (5, 4, 'SystemMenuCreate', '新增', '123', '', 'IFrameView', '/admin/sys_menu/add', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 1, 3, 1, 1, '2025-12-19 18:25:37', '2025-12-25 13:42:58');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (6, 0, 'Dashboard', '首页', 'lucide:layout-dashboard', '/dashboard', '/dashboard/index', '', 'menu', '', '', 0, 0, '', 'normal', 'success', 0, 0, 0, 0, 0, '', 1, 1, 2, 1, '2025-12-23 11:09:08', '2026-01-05 17:41:14');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (8, 4, 'SystemMenuEdit', '修改', '', '', 'IFrameView', '/admin/sys_menu/update', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 3, 3, 1, 1, '2025-12-23 11:23:50', '2025-12-25 13:42:40');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (9, 0, 'Github', 'Github', 'carbon:logo-github', '/vben-admin/github', 'IFrameView', '', 'link', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, 'https://github.com/vbenjs/vue-vben-admin', 30, 1, 2, 1, '2025-12-23 11:28:13', '2026-01-28 14:52:49');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (10, 0, 'VbenDocument', 'Ant Design Vue 版本', 'carbon:hexagon-vertical-solid', '/vben-admin/document', 'IFrameView', '', 'embedded', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, 'https://ant.vben.pro', 40, 1, 2, 1, '2025-12-23 11:31:59', '2026-01-28 14:52:54');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (12, 4, 'SystemMenuDelete', '删除', '', '', 'IFrameView', '/admin/sys_menu/delete', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 2, 3, 1, 1, '2025-12-24 11:32:25', '2025-12-25 13:42:46');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (13, 4, 'SystemMenuList', '列表', '123', '', 'IFrameView', '/admin/sys_menu/list', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 4, 3, 1, 1, '2025-12-19 18:25:37', '2025-12-25 13:43:06');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (14, 1, 'SystemRole', '角色管理', 'lucide:users', '/system/role', '/system/role/index', '', 'menu', '', '', 0, 0, '', 'normal', 'primary', 0, 0, 0, 0, 0, '', 2, 2, 1, 3, '2025-12-24 15:56:05', '2025-12-25 16:24:13');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (15, 14, 'SystemRoleList', '列表', '', '', 'IFrameView', '/admin/sys_admin_role/list', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 4, 3, 1, 1, '2025-12-25 13:42:10', '2025-12-25 13:45:07');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (16, 14, 'SystemRoleCreate', '新增', '', '', 'IFrameView', '/admin/sys_admin_role/add', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 1, 3, 1, 1, '2025-12-25 13:44:04', '2025-12-25 13:44:04');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (17, 14, 'SystemRoleEdit', '修改', '', '', 'IFrameView', '/admin/sys_admin_role/update', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 3, 3, 1, 1, '2025-12-25 13:44:59', '2025-12-25 13:44:59');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (18, 4, 'SystemMenuCheck', '菜单检查', '', '', 'IFrameView', '/admin/sys_menu/check_exist', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 5, 3, 1, 1, '2025-12-25 16:07:23', '2025-12-25 16:07:23');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (19, 2, 'SystemAccountList', '列表', '', '', 'IFrameView', '/admin/sys_admin/list', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 4, 3, 1, 3, '2025-12-25 16:10:51', '2025-12-25 16:24:39');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (20, 2, 'SystemAccountCreate', '新增', '', '', 'IFrameView', '/admin/sys_admin/add', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 1, 3, 1, 3, '2025-12-25 16:56:01', '2025-12-25 16:56:01');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (21, 2, 'SystemAccountEdit', '修改', '', '', 'IFrameView', '/admin/sys_admin/update', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 3, 3, 1, 3, '2025-12-25 16:56:39', '2025-12-25 16:56:39');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (22, 14, 'SystemRoleStatus', '状态', '', '', 'IFrameView', '/admin/sys_admin_role/update_status', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 5, 3, 1, 3, '2025-12-25 16:59:16', '2025-12-25 16:59:16');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (23, 2, 'SystemAccountDetail', '详情', '', '', 'IFrameView', '/admin/sys_admin/info', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 5, 3, 1, 3, '2025-12-25 17:30:33', '2025-12-25 17:30:33');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (24, 2, 'SystemAccountStatus', '状态', '', '', 'IFrameView', '/admin/sys_admin/update_status', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 6, 3, 1, 3, '2025-12-25 18:07:24', '2025-12-25 18:07:24');
INSERT INTO `sys_menu` (`id`, `pid`, `name`, `title`, `icon`, `path`, `component`, `auth_code`, `type`, `active_icon`, `active_path`, `affix_tab`, `affix_tab_order`, `badge`, `badge_type`, `badge_variants`, `hide_children_in_menu`, `hide_in_breadcrumb`, `hide_in_menu`, `hide_in_tab`, `keep_alive`, `link`, `order`, `level`, `status`, `admin_id`, `create_time`, `update_time`) VALUES (25, 2, 'SystemAccountEnum', '枚举', '', '', 'IFrameView', '/admin/sys_admin/get_type', 'button', '', '', 0, 0, '', '', '', 0, 0, 0, 0, 0, '', 7, 3, 1, 1, '2025-12-25 18:28:30', '2025-12-25 18:32:07');




-- INSERT INTO `sys_menu` (`parent_id`, `menu_name`, `menu_type`, `route_path`, `component`, `permission`, `icon`, `sort`, `visible`, `status`) VALUES
-- (0, '系统管理', 1, '/system', '', '', 'setting', 1, 1, 1),
-- (1, '用户管理', 2, '/system/user', 'system/user/index', 'system:user:list', 'user', 1, 1, 1),
-- (1, '角色管理', 2, '/system/role', 'system/role/index', 'system:role:list', 'team', 2, 1, 1),
-- (1, '菜单管理', 2, '/system/menu', 'system/menu/index', 'system:menu:list', 'menu', 3, 1, 1),
-- (1, '部门管理', 2, '/system/dept', 'system/dept/index', 'system:dept:list', 'tree', 4, 1, 1),
-- (1, '字典管理', 2, '/system/dict', 'system/dict/index', 'system:dict:list', 'book', 5, 1, 1),
-- (1, '配置管理', 2, '/system/config', 'system/config/index', 'system:config:list', 'tool', 6, 1, 1),
-- (1, '日志管理', 1, '/system/log', '', '', 'log', 7, 1, 1),
-- (8, '操作日志', 2, '/system/log/operation', 'system/log/operation', 'system:log:operation', 'edit', 1, 1, 1),
-- (8, '登录日志', 2, '/system/log/login', 'system/log/login', 'system:log:login', 'login', 2, 1, 1),
-- (0, '业务管理', 1, '/business', '', '', 'briefcase', 2, 1, 1),
-- (11, '应用用户', 2, '/business/user', 'business/user/index', 'business:user:list', 'user', 1, 1, 1),
-- (11, '任务分组', 2, '/business/group', 'business/group/index', 'business:group:list', 'folder', 2, 1, 1),
-- (11, '项目管理', 2, '/business/project', 'business/project/index', 'business:project:list', 'project', 3, 1, 1),
-- (11, '需求管理', 2, '/business/requirement', 'business/requirement/index', 'business:requirement:list', 'file-text', 4, 1, 1),
-- (11, '任务管理', 2, '/business/task', 'business/task/index', 'business:task:list', 'schedule', 5, 1, 1),
-- (11, '消息通知', 2, '/business/notification', 'business/notification/index', 'business:notification:list', 'bell', 6, 1, 1),
-- (11, '用户反馈', 2, '/business/feedback', 'business/feedback/index', 'business:feedback:list', 'message', 7, 1, 1),
-- (11, '常见问题', 2, '/business/faq', 'business/faq/index', 'business:faq:list', 'question-circle', 8, 1, 1);

-- -- 初始化按钮权限
-- INSERT INTO `sys_menu` (`parent_id`, `menu_name`, `menu_type`, `permission`, `sort`, `status`) VALUES
-- (2, '查询', 3, 'system:user:query', 1, 1),
-- (2, '新增', 3, 'system:user:add', 2, 1),
-- (2, '修改', 3, 'system:user:edit', 3, 1),
-- (2, '删除', 3, 'system:user:delete', 4, 1),
-- (2, '导出', 3, 'system:user:export', 5, 1);

-- 初始化系统配置
INSERT INTO `sys_config` (`config_group`, `config_key`, `config_value`, `config_name`, `config_type`, `sort`, `status`, `remark`) VALUES
('basic', 'site_name', '任务协作系统', '站点名称', 'string', 1, 1, '网站名称'),
('basic', 'site_logo', '/logo.png', '站点Logo', 'string', 2, 1, '网站Logo'),
('basic', 'site_description', '高效的任务协作管理平台', '站点描述', 'string', 3, 1, '网站描述'),
('sms', 'sms_enabled', 'true', '短信功能开关', 'boolean', 1, 1, '是否启用短信功能'),
('sms', 'sms_expire_minutes', '5', '验证码过期时间', 'number', 2, 1, '短信验证码过期时间(分钟)'),
('task', 'task_default_priority', '2', '任务默认优先级', 'number', 1, 1, '新建任务的默认优先级'),
('task', 'task_remind_advance', '1', '任务提醒提前天数', 'number', 2, 1, '任务截止前提醒天数'),
('upload', 'upload_max_size', '10485760', '上传文件大小限制', 'number', 1, 1, '上传文件最大字节数'),
('upload', 'upload_allow_types', '["jpg","jpeg","png","gif","pdf","doc","docx","xls","xlsx"]', '允许上传的文件类型', 'json', 2, 1, '允许上传的文件扩展名'),
('wechat', 'wechat_login_enabled', 'true', '微信登录开关', 'boolean', 1, 1, '是否启用微信登录'),
('requirement', 'requirement_auto_create', 'true', '导入时自动创建需求', 'boolean', 1, 1, '导入任务时是否自动创建需求'),
('requirement', 'requirement_name_from_file', 'true', '使用文件名作为需求名', 'boolean', 2, 1, '导入时是否使用文件名作为需求名称'),
('requirement', 'requirement_export_max_rows', '10000', '导出最大行数', 'number', 3, 1, '单次导出最大行数限制'),
('import', 'import_max_rows', '5000', '导入最大行数', 'number', 1, 1, '单次导入最大行数限制'),
('import', 'import_allow_types', '["xlsx","xls","csv"]', '允许导入的文件类型', 'json', 2, 1, '允许导入的文件扩展名'),
('import', 'import_template_url', '/templates/task_import_template.xlsx', '导入模板下载地址', 'string', 3, 1, '任务导入模板下载地址');

-- 初始化字典
INSERT INTO `sys_dict` (`dict_name`, `dict_code`, `description`, `status`) VALUES
('任务状态', 'task_status', '任务状态字典', 1),
('任务优先级', 'task_priority', '任务优先级字典', 1),
('通知类型', 'notification_type', '通知类型字典', 1),
('反馈类型', 'feedback_type', '反馈类型字典', 1),
('用户状态', 'user_status', '用户状态字典', 1),
('需求来源类型', 'requirement_source_type', '需求来源类型字典', 1),
('需求状态', 'requirement_status', '需求状态字典', 1),
('项目状态', 'project_status', '项目状态字典', 1),
('导入状态', 'import_status', '导入状态字典', 1);

-- 初始化字典项
INSERT INTO `sys_dict_item` (`dict_id`, `item_label`, `item_value`, `item_style`, `sort`, `status`) VALUES
(1, '待处理', '1', 'warning', 1, 1),
(1, '进行中', '2', 'primary', 2, 1),
(1, '已完成', '3', 'success', 3, 1),
(1, '已取消', '4', 'info', 4, 1),
(2, '低', '1', 'info', 1, 1),
(2, '中', '2', 'warning', 2, 1),
(2, '高', '3', 'danger', 3, 1),
(2, '紧急', '4', 'danger', 4, 1),
(3, '任务通知', '1', 'primary', 1, 1),
(3, '系统通知', '2', 'warning', 2, 1),
(3, '分组通知', '3', 'success', 3, 1),
(4, '功能建议', '1', 'primary', 1, 1),
(4, '问题反馈', '2', 'danger', 2, 1),
(4, '其他', '3', 'info', 3, 1),
(5, '禁用', '0', 'danger', 1, 1),
(5, '启用', '1', 'success', 2, 1),
(6, '手动创建', '1', 'primary', 1, 1),
(6, '文件导入', '2', 'success', 2, 1),
(7, '待处理', '1', 'warning', 1, 1),
(7, '进行中', '2', 'primary', 2, 1),
(7, '已完成', '3', 'success', 3, 1),
(7, '已关闭', '4', 'info', 4, 1),
(8, '未开始', '1', 'info', 1, 1),
(8, '进行中', '2', 'primary', 2, 1),
(8, '已完成', '3', 'success', 3, 1),
(8, '已暂停', '4', 'warning', 4, 1),
(9, '进行中', '1', 'primary', 1, 1),
(9, '成功', '2', 'success', 2, 1),
(9, '部分成功', '3', 'warning', 3, 1),
(9, '失败', '4', 'danger', 4, 1);

-- 初始化部门
INSERT INTO `sys_dept` (`parent_id`, `dept_name`, `dept_code`, `sort`, `status`) VALUES
(0, '总公司', 'HQ', 1, 1),
(1, '产品部', 'PRODUCT', 1, 1),
(1, '技术部', 'TECH', 2, 1),
(1, '设计部', 'DESIGN', 3, 1),
(1, '运营部', 'OPERATION', 4, 1),
(1, '市场部', 'MARKET', 5, 1);

-- 初始化FAQ
INSERT INTO `tk_faq` (`question`, `answer`, `category`, `sort`, `status`) VALUES
('如何创建任务分组？', '在分组页面点击右上角的"+"按钮，输入分组名称和描述即可创建新的任务分组。', '任务管理', 1, 1),
('如何邀请队员加入分组？', '进入分组详情页面，点击"添加成员"按钮，输入队员手机号即可邀请。', '任务管理', 2, 1),
('如何修改个人信息？', '在"我的"页面点击"个人资料"，即可修改您的昵称、邮箱、职位等信息。', '个人中心', 3, 1),
('如何批量分配任务？', '在任务列表中选择多个待处理的任务，然后选择负责人进行批量分配。', '任务管理', 4, 1),
('忘记密码怎么办？', '在登录页面点击"忘记密码"，通过手机验证码重置密码。', '账号相关', 5, 1);


-- =====================================================
-- 第四部分：视图和存储过程
-- =====================================================

-- 创建任务统计视图
CREATE OR REPLACE VIEW `v_task_statistics` AS
SELECT 
    t.id AS task_id,
    t.title,
    t.status,
    t.priority,
    t.due_date,
    g.group_name,
    u.nickname AS creator_name,
    COUNT(DISTINCT ta.user_id) AS assignee_count,
    COUNT(DISTINCT tc.id) AS comment_count,
    COUNT(DISTINCT tatt.id) AS attachment_count
FROM tk_task t
LEFT JOIN tk_task_group g ON t.group_id = g.id
LEFT JOIN tk_user u ON t.creator_id = u.id
LEFT JOIN tk_task_assignee ta ON t.id = ta.task_id
LEFT JOIN tk_task_comment tc ON t.id = tc.task_id
LEFT JOIN tk_task_attachment tatt ON t.id = tatt.task_id
WHERE t.deleted_at IS NULL
GROUP BY t.id;

-- 创建用户任务统计视图
CREATE OR REPLACE VIEW `v_user_task_statistics` AS
SELECT 
    u.id AS user_id,
    u.nickname,
    COUNT(DISTINCT CASE WHEN t.status = 1 THEN t.id END) AS pending_count,
    COUNT(DISTINCT CASE WHEN t.status = 2 THEN t.id END) AS in_progress_count,
    COUNT(DISTINCT CASE WHEN t.status = 3 THEN t.id END) AS completed_count,
    COUNT(DISTINCT CASE WHEN t.status = 4 THEN t.id END) AS cancelled_count,
    COUNT(DISTINCT CASE WHEN t.due_date < CURDATE() AND t.status NOT IN (3, 4) THEN t.id END) AS overdue_count
FROM tk_user u
LEFT JOIN tk_task_assignee ta ON u.id = ta.user_id
LEFT JOIN tk_task t ON ta.task_id = t.id AND t.deleted_at IS NULL
WHERE u.deleted_at IS NULL
GROUP BY u.id;

-- 创建需求任务统计视图
CREATE OR REPLACE VIEW `v_requirement_statistics` AS
SELECT 
    r.id AS requirement_id,
    r.requirement_name,
    r.requirement_code,
    r.source_type,
    r.source_file_name,
    r.status,
    r.priority,
    r.owner_id,
    u.nickname AS owner_name,
    p.project_name,
    COUNT(DISTINCT t.id) AS total_task_count,
    COUNT(DISTINCT CASE WHEN t.status = 1 THEN t.id END) AS pending_count,
    COUNT(DISTINCT CASE WHEN t.status = 2 THEN t.id END) AS in_progress_count,
    COUNT(DISTINCT CASE WHEN t.status = 3 THEN t.id END) AS completed_count,
    COUNT(DISTINCT CASE WHEN t.status = 4 THEN t.id END) AS cancelled_count,
    COUNT(DISTINCT CASE WHEN t.due_date < CURDATE() AND t.status NOT IN (3, 4) THEN t.id END) AS overdue_count,
    ROUND(COUNT(DISTINCT CASE WHEN t.status = 3 THEN t.id END) * 100.0 / NULLIF(COUNT(DISTINCT t.id), 0)) AS progress
FROM tk_requirement r
LEFT JOIN tk_task t ON r.id = t.requirement_id AND t.deleted_at IS NULL
LEFT JOIN tk_user u ON r.owner_id = u.id
LEFT JOIN tk_project p ON r.project_id = p.id
WHERE r.deleted_at IS NULL
GROUP BY r.id;

-- 创建需求导入详情视图
CREATE OR REPLACE VIEW `v_requirement_import_detail` AS
SELECT 
    ri.id AS import_id,
    ri.file_name,
    ri.total_rows,
    ri.success_rows,
    ri.fail_rows,
    ri.import_status,
    ri.import_time,
    u.nickname AS importer_name,
    r.requirement_name,
    COUNT(DISTINCT t.id) AS imported_task_count
FROM tk_requirement_import ri
LEFT JOIN tk_user u ON ri.import_by = u.id
LEFT JOIN tk_requirement r ON ri.requirement_id = r.id
LEFT JOIN tk_task t ON t.import_batch_id = CONCAT('IMPORT_', ri.id)
GROUP BY ri.id;


-- =====================================================
-- 第五部分：索引优化建议
-- =====================================================

-- 组合索引优化查询性能
ALTER TABLE `tk_task` ADD INDEX `idx_status_due_date` (`status`, `due_date`);
ALTER TABLE `tk_task` ADD INDEX `idx_creator_status` (`creator_id`, `status`);
ALTER TABLE `tk_notification` ADD INDEX `idx_user_read` (`user_id`, `is_read`);


-- =====================================================
-- 数据库设计说明
-- =====================================================
-- 
-- 1. 命名规范：
--    - 系统管理表使用 sys_ 前缀
--    - 业务表使用 tk_ 前缀
--    - 主键统一使用 id (BIGINT UNSIGNED AUTO_INCREMENT)
--    - 外键字段使用 xxx_id 格式
--    - 时间字段使用 xxx_time 格式
--    - 状态字段使用 status
--    - 删除时间使用 deleted_at (DATETIME DEFAULT NULL)
--
-- 2. 字段规范：
--    - 所有表都有 create_time 和 update_time
--    - 重要表有 create_by 和 update_by
--    - 使用 deleted_at 软删除时间戳
--    - 状态字段使用 TINYINT 类型
--    - 金额使用 DECIMAL 类型
--    - 大文本使用 TEXT 类型
--    - INT 类型默认值为 0
--    - VARCHAR 类型默认值为 ''
--    - TINYINT 类型默认值为 0 或 1
--
-- 3. 索引规范：
--    - 主键自动创建聚簇索引
--    - 外键字段创建索引
--    - 常用查询条件创建索引
--    - 组合索引遵循最左匹配原则
--    - deleted_at 字段创建索引
--
-- 4. 扩展性设计：
--    - sys_config 使用 key-value 结构支持灵活配置
--    - sys_dict 支持动态数据字典
--    - 预留扩展字段
--
-- 5. 安全性设计：
--    - 密码加密存储
--    - 敏感操作记录日志
--    - 登录日志记录
--    - 验证码过期机制
