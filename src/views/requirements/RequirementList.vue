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
      <span class="navbar-title">需求列表</span>
      <button class="add-btn">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 5v14M5 12h14"/>
        </svg>
        新建
      </button>
    </div>

    <div class="filter-bar">
      <div class="search-box" :class="{ focus: searchFocus }">
        <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="11" cy="11" r="8"/>
          <path d="M21 21l-4.35-4.35"/>
        </svg>
        <input
          v-model="searchKeyword"
          type="text"
          placeholder="搜索需求..."
          @focus="searchFocus = true"
          @blur="searchFocus = false"
        />
      </div>
      <div class="filter-select-wrapper">
        <select v-model="filterStatus" class="filter-select">
          <option value="">全部状态</option>
          <option value="1">待处理</option>
          <option value="2">进行中</option>
          <option value="3">已完成</option>
          <option value="4">已关闭</option>
        </select>
        <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M6 9l6 6 6-6"/>
        </svg>
      </div>
    </div>

    <!-- 统计卡片 -->
    <div class="stats-row">
      <div class="stat-card">
        <span class="stat-value">{{ requirements.length }}</span>
        <span class="stat-label">需求总数</span>
      </div>
      <div class="stat-card">
        <span class="stat-value">{{ inProgressCount }}</span>
        <span class="stat-label">进行中</span>
      </div>
      <div class="stat-card">
        <span class="stat-value">{{ completedCount }}</span>
        <span class="stat-label">已完成</span>
      </div>
    </div>

    <div class="requirement-list">
      <div
        v-for="req in requirements"
        :key="req.id"
        class="requirement-card"
        @click="$router.push(`/projects/${projectId}/requirements/${req.id}`)"
      >
        <div class="req-header">
          <div class="req-priority" :class="`priority-${req.priority}`">
            <span class="priority-dot"></span>
            {{ getPriorityText(req.priority) }}
          </div>
          <div class="req-status" :class="`status-${req.status}`">
            {{ getStatusText(req.status) }}
          </div>
        </div>
        <h3 class="req-name">{{ req.name }}</h3>
        <div class="req-code">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
            <polyline points="14,2 14,8 20,8"/>
          </svg>
          {{ req.code }}
        </div>
        <div class="req-progress">
          <div class="progress-info">
            <span>任务进度</span>
            <span class="progress-text">{{ req.task_count }}/{{ req.total }}</span>
          </div>
          <div class="progress-bar">
            <div class="progress-fill" :style="{ width: req.progress + '%' }"></div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()
const projectId = route.params.id

const searchFocus = ref(false)
const searchKeyword = ref('')
const filterStatus = ref('')

const requirements = ref([
  { id: 1, name: '用户模块 - 登录注册功能', code: 'REQ001', priority: 3, status: 2, task_count: 5, total: 10, progress: 50 },
  { id: 2, name: '商品模块 - 商品展示功能', code: 'REQ002', priority: 2, status: 3, task_count: 3, total: 3, progress: 100 },
  { id: 3, name: '订单模块 - 订单处理功能', code: 'REQ003', priority: 3, status: 1, task_count: 2, total: 8, progress: 25 },
  { id: 4, name: '支付模块 - 支付功能', code: 'REQ004', priority: 4, status: 1, task_count: 0, total: 5, progress: 0 },
  { id: 5, name: '评论模块 - 用户评论功能', code: 'REQ005', priority: 1, status: 4, task_count: 4, total: 4, progress: 100 }
])

const inProgressCount = computed(() => requirements.value.filter(r => r.status === 2).length)
const completedCount = computed(() => requirements.value.filter(r => r.status === 3).length)

const getPriorityText = (p) => ({ 1: '低', 2: '中', 3: '高', 4: '紧急' }[p] || '中')
const getStatusText = (s) => ({ 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')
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
  height: 220px;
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
  top: 80px;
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

.back-btn {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 10px;
  color: white;
}

.back-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.add-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  color: white;
  font-size: 14px;
  font-weight: 500;
  background: rgba(255, 255, 255, 0.2);
  padding: 8px 14px;
  border-radius: 20px;
}

.add-btn svg {
  width: 16px;
  height: 16px;
}

.filter-bar {
  position: relative;
  z-index: 10;
  display: flex;
  gap: 10px;
  padding: 16px;
}

.search-box {
  flex: 1;
  display: flex;
  align-items: center;
  background: white;
  border-radius: 12px;
  padding: 0 14px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
}

.search-box.focus {
  box-shadow: 0 2px 12px rgba(240, 147, 251, 0.2);
}

.search-icon {
  width: 18px;
  height: 18px;
  color: #999;
}

.search-box input {
  flex: 1;
  padding: 12px 10px;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
}

.filter-select-wrapper {
  position: relative;
}

.filter-select {
  appearance: none;
  padding: 12px 32px 12px 14px;
  border-radius: 12px;
  background: white;
  font-size: 13px;
  border: none;
  cursor: pointer;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
}

.select-arrow {
  position: absolute;
  right: 10px;
  top: 50%;
  transform: translateY(-50%);
  width: 16px;
  height: 16px;
  color: #999;
  pointer-events: none;
}

.stats-row {
  position: relative;
  z-index: 10;
  display: flex;
  gap: 12px;
  padding: 0 16px 16px;
}

.stat-card {
  flex: 1;
  background: white;
  border-radius: 12px;
  padding: 16px;
  text-align: center;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
}

.stat-value {
  display: block;
  font-size: 24px;
  font-weight: 700;
  color: #667eea;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

.requirement-list {
  position: relative;
  z-index: 10;
  padding: 0 16px;
}

.requirement-card {
  background: white;
  border-radius: 16px;
  padding: 18px;
  margin-bottom: 12px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
  transition: all 0.3s;
}

.requirement-card:active {
  transform: scale(0.98);
}

.req-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.req-priority {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 500;
}

.priority-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.priority-1 { color: #8c8c8c; }
.priority-1 .priority-dot { background: #8c8c8c; }
.priority-2 { color: #1890ff; }
.priority-2 .priority-dot { background: #1890ff; }
.priority-3 { color: #faad14; }
.priority-3 .priority-dot { background: #faad14; }
.priority-4 { color: #f5222d; }
.priority-4 .priority-dot { background: #f5222d; }

.req-status {
  font-size: 11px;
  padding: 4px 12px;
  border-radius: 20px;
  font-weight: 500;
}

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.req-name {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin: 0 0 8px;
}

.req-code {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #999;
  margin-bottom: 14px;
}

.req-code svg {
  width: 14px;
  height: 14px;
}

.req-progress {
  padding-top: 12px;
  border-top: 1px solid #f0f0f0;
}

.progress-info {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #999;
  margin-bottom: 8px;
}

.progress-text {
  color: #667eea;
  font-weight: 600;
}

.progress-bar {
  height: 6px;
  background: #f0f0f0;
  border-radius: 3px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
  border-radius: 3px;
  transition: width 0.3s;
}
</style>