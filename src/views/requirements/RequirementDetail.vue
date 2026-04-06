<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="navbar">
      <button class="back-btn" @click="$router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">需求详情</span>
      <button class="more-btn">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="1"/>
          <circle cx="19" cy="12" r="1"/>
          <circle cx="5" cy="12" r="1"/>
        </svg>
      </button>
    </div>

    <div class="detail-content" v-if="requirement">
      <!-- 需求头部卡片 -->
      <div class="req-header-card">
        <div class="req-badges">
          <div class="req-priority" :class="`priority-${requirement.priority}`">
            <span class="priority-dot"></span>
            {{ getPriorityText(requirement.priority) }}
          </div>
          <div class="req-status" :class="`status-${requirement.status}`">
            {{ getStatusText(requirement.status) }}
          </div>
        </div>
        <h2 class="req-name">{{ requirement.requirement_name }}</h2>
        <div class="req-code">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
            <polyline points="14,2 14,8 20,8"/>
          </svg>
          {{ requirement.requirement_code }}
        </div>
      </div>

      <!-- 需求信息 -->
      <div class="info-card">
        <div class="card-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <circle cx="12" cy="12" r="10"/>
            <line x1="12" y1="16" x2="12" y2="12"/>
            <line x1="12" y1="8" x2="12.01" y2="8"/>
          </svg>
          <span>基本信息</span>
        </div>
        <div class="info-list">
          <div class="info-row">
            <span class="label">负责人</span>
            <div class="value with-avatar">
              <div class="avatar">{{  requirement.owner?.name?.charAt(0) || '?' }}</div>
              {{ requirement.owner || '未分配' }}
            </div>
          </div>
          <div class="info-row">
            <span class="label">需求周期</span>
            <span class="value">{{ requirement.start_date }} ~ {{ requirement.end_date }}</span>
          </div>
          <div class="info-row">
            <span class="label">创建时间</span>
            <span class="value">{{requirement.create_time}}</span>
          </div>
          <div class="info-row">
            <span class="label">任务总数</span>
            <span class="value highlight">{{ requirement.task_count }} 个</span>
          </div>
        </div>
      </div>

      <!-- 需求描述 -->
      <div class="desc-card">
        <div class="card-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
            <polyline points="14,2 14,8 20,8"/>
            <line x1="16" y1="13" x2="8" y2="13"/>
            <line x1="16" y1="17" x2="8" y2="17"/>
          </svg>
          <span>需求描述</span>
        </div>
        <p class="description">{{ requirement.description }}</p>
      </div>

      <!-- 关联任务 -->
      <div class="task-section">
        <div class="section-header">
          <div class="section-title">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M9 11l3 3L22 4"/>
              <path d="M21 12v7a2 2 0 01-2 2H5a2 2 0 01-2-2V5a2 2 0 012-2h11"/>
            </svg>
            关联任务
            <span class="task-count">{{ tasks.length }}</span>
          </div>
          <button class="export-btn" @click="handleExport">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/>
              <polyline points="7,10 12,15 17,10"/>
              <line x1="12" y1="15" x2="12" y2="3"/>
            </svg>
            导出
          </button>
        </div>

        <div class="task-list">
          <div
            v-for="task in tasks"
            :key="task.id"
            class="task-item"
            @click="$router.push(`/tasks/${task.id}`)"
          >
            <div class="task-checkbox" :class="{ done: task.status === 3 }">
              <svg v-if="task.status === 3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <polyline points="20,6 9,17 4,12"/>
              </svg>
            </div>
            <div class="task-content">
              <span class="task-title">{{ task.title }}</span>
              <div class="task-meta">
                <div class="task-owner" v-if="task.owner_info.nickname">
                  <div class="owner-avatar">{{ task.owner_info.nickname.charAt(0) }}</div>
                  {{ task.owner_info.nickname }}
                </div>
                <span class="task-status" :class="`status-${task.status}`">
                  {{ getTaskStatusText(task.status) }}
                </span>
              </div>
            </div>
            <svg class="task-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M9 18l6-6-6-6"/>
            </svg>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useRequirementStore } from '@/stores/requirement'
import {useTaskStore} from '@/stores/task'

const route = useRoute()
const requirementStore = useRequirementStore()
const taskStore = useTaskStore();
const projectId = route.params.id
const requirementId = route.params.reqId


const requirement = ref({
  id: 1,
  name: '用户模块 - 登录注册功能',
  code: 'REQ001',
  priority: 3,
  status: 2,
  description: '实现用户注册、登录、个人资料等功能。包括手机号验证码登录、密码登录、第三方登录（微信、QQ）、用户个人资料查看与编辑、头像上传等功能。'
})

const tasks = ref([
  // { id: 1, title: '完成用户登录功能', owner_name: '李四', status: 2 },
  // { id: 2, title: '实现用户注册功能', owner_name: '李四', status: 1 },
  // { id: 3, title: '个人资料编辑功能', owner_name: '王五', status: 1 },
  // { id: 4, title: '头像上传功能', owner_name: null, status: 0 }
])

const getPriorityText = (p) => ({ 1: '低', 2: '中', 3: '高', 4: '紧急' }[p] || '中')
const getStatusText = (s) => ({ 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')
const getTaskStatusText = (s) => ({ 0: '未指派', 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')

const handleExport = () => {
  alert('导出任务列表为Excel文件')
}
// 获取详情信息
onMounted(async () => {
  requirement.value = await requirementStore.getRequirementById(requirementId)
  tasks.value = await taskStore.fetchTasks({requirement_id:requirementId})
})
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f8fafc;
  position: relative;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 280px;
  pointer-events: none;
  z-index: 0;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.5;
}

.blob-1 {
  width: 180px;
  height: 180px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  top: -30px;
  right: -30px;
}

.blob-2 {
  width: 140px;
  height: 140px;
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  top: 100px;
  left: -30px;
}

.navbar {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 50px 16px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn, .more-btn {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 10px;
  color: white;
}

.back-btn svg, .more-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.detail-content {
  position: relative;
  z-index: 10;
  padding: 16px;
}

.req-header-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.req-badges {
  display: flex;
  gap: 10px;
  margin-bottom: 12px;
}

.req-priority {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 500;
  padding: 4px 12px;
  border-radius: 20px;
}

.priority-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.priority-1 { background: #f5f5f5; color: #8c8c8c; }
.priority-1 .priority-dot { background: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-2 .priority-dot { background: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-3 .priority-dot { background: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }
.priority-4 .priority-dot { background: #f5222d; }

.req-status {
  font-size: 12px;
  padding: 4px 12px;
  border-radius: 20px;
  font-weight: 500;
}

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.req-name {
  font-size: 18px;
  font-weight: 700;
  color: #333;
  margin: 0 0 10px;
}

.req-code {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #999;
}

.req-code svg {
  width: 16px;
  height: 16px;
}

.info-card, .desc-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.card-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid #f0f0f0;
}

.card-header svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.info-list {
  display: flex;
  flex-direction: column;
}

.info-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 0;
}

.info-row:not(:last-child) {
  border-bottom: 1px solid #f5f5f5;
}

.label {
  font-size: 14px;
  color: #999;
}

.value {
  font-size: 14px;
  color: #333;
  font-weight: 500;
}

.value.highlight {
  color: #667eea;
}

.value.with-avatar {
  display: flex;
  align-items: center;
  gap: 8px;
}

.avatar {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 600;
}

.description {
  font-size: 14px;
  color: #666;
  line-height: 1.7;
  margin: 0;
}

.task-section {
  background: white;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
}

.section-title svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.task-count {
  font-size: 12px;
  background: #667eea;
  color: white;
  padding: 2px 10px;
  border-radius: 20px;
}

.export-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #667eea;
  font-size: 14px;
  font-weight: 500;
  background: none;
  border: none;
  cursor: pointer;
}

.export-btn svg {
  width: 18px;
  height: 18px;
}

.task-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.task-item {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px;
  background: #fafafa;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.3s;
}

.task-item:active {
  background: #f0f0f0;
}

.task-checkbox {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  border: 2px solid #ddd;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.task-checkbox.done {
  background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
  border-color: #52c41a;
}

.task-checkbox.done svg {
  width: 14px;
  height: 14px;
  color: white;
}

.task-content {
  flex: 1;
  min-width: 0;
}

.task-title {
  display: block;
  font-size: 14px;
  font-weight: 500;
  color: #333;
  margin-bottom: 6px;
}

.task-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.task-owner {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #999;
}

.owner-avatar {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 10px;
  font-weight: 600;
}

.task-status {
  font-size: 11px;
  padding: 3px 10px;
  border-radius: 20px;
  font-weight: 500;
}

.task-arrow {
  width: 18px;
  height: 18px;
  color: #ccc;
}
</style>