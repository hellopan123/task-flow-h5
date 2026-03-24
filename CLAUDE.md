# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

- **Project Name**: 任务协作管理系统 (Task Collaboration H5)
- **Type**: Vue 3 + Vite H5 WebApp (移动端优先)
- **Node version**: ES Modules (`"type": "module"`)
- **Package manager**: npm
- **Core Dependencies**: vue@3, vue-router@4, pinia, xlsx (Excel处理)

## Commands

```bash
npm install      # Install dependencies
npm run dev       # Start dev server (http://localhost:5173)
npm run build     # Build for production
npm run preview   # Preview production build
```

## Project Structure

```
src/
├── router/           # Vue Router 配置
│   └── index.js      # 路由定义，包含所有页面路由
├── stores/           # Pinia 状态管理
│   ├── user.js       # 用户状态、登录/登出
│   ├── project.js    # 项目数据
│   ├── task.js       # 任务数据、任务统计
│   ├── employee.js   # 员工数据
│   └── notification.js  # 消息通知
├── views/            # 页面组件
│   ├── LandingPage.vue      # 落地页（未登录可见）
│   ├── login/LoginPage.vue  # 登录页
│   ├── register/RegisterPage.vue  # 注册页
│   ├── home/HomePage.vue    # 首页（任务统计、指派任务）
│   ├── projects/            # 项目模块
│   │   ├── ProjectList.vue
│   │   └── ProjectDetail.vue
│   ├── requirements/        # 需求模块
│   │   ├── RequirementList.vue
│   │   └── RequirementDetail.vue
│   ├── tasks/              # 任务模块
│   │   ├── TaskList.vue    # 任务列表（全部/我发布的/指派给我）
│   │   ├── CreateTask.vue  # 创建单个任务
│   │   ├── BatchCreateTask.vue  # 批量创建任务（Excel导入）
│   │   └── TaskDetail.vue  # 任务详情、状态流转
│   ├── employees/          # 员工管理模块
│   │   ├── EmployeeList.vue
│   │   └── EmployeeDetail.vue
│   ├── profile/            # 个人中心模块
│   │   ├── ProfilePage.vue
│   │   ├── EditProfile.vue
│   │   └── ChangePassword.vue
│   └── notifications/NotificationList.vue  # 消息通知
├── App.vue           # 根组件
└── main.js           # 应用入口
```

## 功能说明

### 已实现功能

1. **认证系统**
   - 登录/注册页面
   - Token 状态管理
   - 路由权限控制

2. **首页** (/home)
   - 任务统计数据（待处理/进行中/已完成/已关闭）
   - 指派给我的任务列表
   - 本周工作概览

3. **项目管理** (/projects)
   - 项目列表（搜索、创建）
   - 项目详情（成员管理、需求列表、进度显示）
   - 项目状态：未开始/进行中/已完成/已暂停

4. **需求管理** (/projects/:id/requirements)
   - 需求列表（筛选、搜索）
   - 需求详情（关联任务、导出Excel）
   - 任务数量和进度条展示

5. **任务管理** (/tasks)
   - 任务列表（Tab切换：全部/我发布的/指派给我）
   - 筛选功能（状态、优先级）
   - 创建单个任务
   - 批量创建任务（Excel导入、分组规则）
   - 任务详情（状态流转、附件、评论）
   - 任务状态：未指派/未开始/进行中/已完成/已关闭

6. **任务操作权限**
   - 发布者：可指派任务、审核任务、关闭任务
   - 负责人：可开始任务、完成任务（需上传资料）
   - 完成任务时需上传截图、资料文件、备注

7. **员工管理** (/employees)
   - 员工列表（搜索）
   - 添加员工
   - 员工详情（任务统计）

8. **个人中心** (/profile)
   - 个人资料展示和编辑
   - 修改密码
   - 消息通知入口
   - 退出登录

### 关键业务流程

1. **任务创建流程**: 选择需求 → 填写任务信息 → 选择负责人 → 提交
2. **批量创建流程**: 选择需求 → 上传Excel → 设置分组规则 → 确认创建
3. **任务状态流转**: 未指派 → 未开始 → 进行中 → 已完成 → 已关闭

## 数据库表（参考 database_schema.sql）

核心业务表：
- `tk_user` - 应用用户
- `tk_project` - 项目
- `tk_project_member` - 项目成员
- `tk_requirement` - 需求
- `tk_task` - 任务
- `tk_task_attachment` - 任务附件
- `tk_task_comment` - 任务评论
- `tk_notification` - 消息通知

## 注意事项

- 这是一个 H5 项目，设计为移动端优先
- 当前为前端模拟数据，后端 API 待实现
- 使用 xlsx 库处理 Excel 文件导入导出
- 路由守卫会检查登录状态，未登录会跳转到登录页