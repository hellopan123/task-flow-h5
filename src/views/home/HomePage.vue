<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <div class="navbar-title">任务协作</div>
      <div class="navbar-actions">
        <span class="nav-icon" @click="$router.push('/notifications')">🔔</span>
        <span class="nav-icon" @click="$router.push('/profile/edit')">⚙️</span>
      </div>
    </div>

    <!-- 欢迎区域 -->
    <div class="welcome-section">
      <div class="welcome-text">欢迎回来，{{ userStore.userInfo?.nickname || '用户' }}</div>
      <div class="welcome-date">{{ currentDate }}</div>
    </div>

    <!-- 任务统计 -->
    <div class="stats-section">
      <div class="section-title">📊 我的任务统计</div>
      <div class="stats-grid">
        <div class="stat-card">
          <div class="stat-num">{{ taskStats.pending }}</div>
          <div class="stat-label">待处理</div>
        </div>
        <div class="stat-card">
          <div class="stat-num in-progress">{{ taskStats.inProgress }}</div>
          <div class="stat-label">进行中</div>
        </div>
        <div class="stat-card">
          <div class="stat-num completed">{{ taskStats.completed }}</div>
          <div class="stat-label">已完成</div>
        </div>
        <div class="stat-card">
          <div class="stat-num closed">{{ taskStats.closed }}</div>
          <div class="stat-label">已关闭</div>
        </div>
      </div>
    </div>

    <!-- 指派给我的任务 -->
    <div class="tasks-section">
      <div class="section-header">
        <span class="section-title">📋 指派给我的任务</span>
        <span class="see-all" @click="$router.push('/tasks?type=assigned')">全部 ▶</span>
      </div>
      <div class="task-list" v-if="assignedTasks.length">
        <div
          v-for="task in assignedTasks"
          :key="task.id"
          class="task-card"
          @click="$router.push(`/tasks/${task.id}`)"
        >
          <div class="task-header">
            <span class="priority-tag" :class="`priority-${task.priority}`">
              {{ getPriorityText(task.priority) }}
            </span>
            <span class="task-title">{{ task.title }}</span>
          </div>
          <div class="task-info">
            <span>{{ task.requirement_name }}</span>
            <span v-if="task.due_date">截止: {{ task.due_date }}</span>
          </div>
        </div>
      </div>
      <div class="empty-state" v-else>
        <span>暂无指派任务</span>
      </div>
    </div>

    <!-- 本周概览 -->
    <div class="overview-section">
      <div class="section-title">📈 本周工作概览</div>
      <div class="overview-list">
        <div class="overview-item">
          <span class="overview-label">已完成任务</span>
          <span class="overview-value completed">{{ taskStats.completed }}</span>
        </div>
        <div class="overview-item">
          <span class="overview-label">超时任务</span>
          <span class="overview-value overdue">2</span>
        </div>
        <div class="overview-item">
          <span class="overview-label">新增任务</span>
          <span class="overview-value">8</span>
        </div>
      </div>
    </div>

    <!-- 底部导航 -->
    <div class="tabbar">
      <div class="tab-item active">
        <span class="tab-icon">🏠</span>
        <span class="tab-label">首页</span>
      </div>
      <div class="tab-item" @click="$router.push('/projects')">
        <span class="tab-icon">📁</span>
        <span class="tab-label">项目</span>
      </div>
      <div class="tab-item" @click="$router.push('/tasks')">
        <span class="tab-icon">✓</span>
        <span class="tab-label">任务</span>
      </div>
      <div class="tab-item" @click="$router.push('/employees')">
        <span class="tab-icon">👥</span>
        <span class="tab-label">员工</span>
      </div>
      <div class="tab-item" @click="$router.push('/profile')">
        <span class="tab-icon">👤</span>
        <span class="tab-label">我的</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useUserStore } from '@/stores/user'
import { useTaskStore } from '@/stores/task'

const userStore = useUserStore()
const taskStore = useTaskStore()

const currentDate = ref('')

const taskStats = computed(() => taskStore.taskStats)

const assignedTasks = computed(() => {
  const tasks = taskStore.fetchTasks({ type: 'assigned' })
  return tasks.slice(0, 5)
})

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

onMounted(() => {
  const now = new Date()
  const options = { year: 'numeric', month: 'long', day: 'numeric', weekday: 'long' }
  currentDate.value = now.toLocaleDateString('zh-CN', options)

  // 如果未登录，设置一个默认用户
  if (!userStore.isLoggedIn) {
    userStore.setUserInfo({
      id: 1,
      nickname: '张三',
      phone: '13888888888'
    })
  }
})
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f5f5f5;
  padding-bottom: 70px;
}

.navbar {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 50px 16px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  color: white;
}

.navbar-title {
  font-size: 20px;
  font-weight: 600;
}

.navbar-actions {
  display: flex;
  gap: 16px;
}

.nav-icon {
  font-size: 20px;
}

.welcome-section {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 16px 30px;
  color: white;
  margin-top: -20px;
}

.welcome-text {
  font-size: 24px;
  font-weight: 600;
  margin-bottom: 8px;
}

.welcome-date {
  font-size: 14px;
  opacity: 0.9;
}

.stats-section {
  background: white;
  margin: -20px 16px 12px;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
}

.section-title {
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin-bottom: 12px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
}

.stat-card {
  text-align: center;
  padding: 12px 8px;
  background: #f5f5f5;
  border-radius: 8px;
}

.stat-num {
  font-size: 24px;
  font-weight: 700;
  color: #faad14;
}

.stat-num.in-progress {
  color: #1890ff;
}

.stat-num.completed {
  color: #52c41a;
}

.stat-num.closed {
  color: #8c8c8c;
}

.stat-label {
  font-size: 12px;
  color: #666;
  margin-top: 4px;
}

.tasks-section, .overview-section {
  background: white;
  margin: 0 16px 12px;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.see-all {
  font-size: 13px;
  color: #1890ff;
}

.task-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.task-card {
  padding: 12px;
  background: #f9f9f9;
  border-radius: 8px;
  cursor: pointer;
}

.task-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}

.priority-tag {
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 4px;
  background: #f0f0f0;
}

.priority-1 {
  background: #f0f0f0;
  color: #8c8c8c;
}

.priority-2 {
  background: #e6f7ff;
  color: #1890ff;
}

.priority-3 {
  background: #fffbe6;
  color: #faad14;
}

.priority-4 {
  background: #fff1f0;
  color: #f5222d;
}

.task-title {
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.task-info {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #999;
}

.empty-state {
  text-align: center;
  padding: 20px;
  color: #999;
  font-size: 14px;
}

.overview-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.overview-item {
  display: flex;
  justify-content: space-between;
  padding: 10px 0;
  border-bottom: 1px solid #f0f0f0;
}

.overview-item:last-child {
  border-bottom: none;
}

.overview-label {
  color: #666;
}

.overview-value {
  font-weight: 600;
  color: #333;
}

.overview-value.completed {
  color: #52c41a;
}

.overview-value.overdue {
  color: #f5222d;
}

.tabbar {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: 60px;
  background: white;
  display: flex;
  border-top: 1px solid #eee;
  box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05);
  z-index: 100;
}

.tab-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 4px;
  cursor: pointer;
  transition: color 0.2s;
}

.tab-item.active {
  color: #1890ff;
}

.tab-icon {
  font-size: 20px;
}

.tab-label {
  font-size: 12px;
}
</style>