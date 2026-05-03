<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <div class="navbar-left">
        <div class="user-avatar-mini">
          <span>Z</span>
        </div>
        <div class="greeting">
          <span class="greeting-text">你好，</span>
          <span class="user-name">{{ userStore.userInfo?.nickname || '用户' }}</span>
        </div>
      </div>
      <div class="navbar-right">
        <button class="nav-icon-btn" @click="$router.push('/notifications')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/>
            <path d="M13.73 21a2 2 0 01-3.46 0"/>
          </svg>
          <span class="notification-dot" v-if="unreadCount"></span>
        </button>
      </div>
    </div>

    <!-- 主要内容区域 -->
    <div class="page-content">
      <!-- 日期显示 -->
      <div class="date-section">
        <div class="date-display">
          <span class="date-day">{{ currentDay }}</span>
          <div class="date-info">
            <span class="date-week">{{ currentWeek }}</span>
            <span class="date-year">{{ currentYear }}</span>
          </div>
        </div>
      </div>

      <!-- 任务统计卡片 -->
      <div class="stats-card">
        <div class="stats-header">
          <h2 class="stats-title">任务概览</h2>
          <span class="stats-period">本周</span>
        </div>
        <div class="stats-grid">
          <div class="stat-item" v-for="(stat, index) in taskStatsList" :key="index">
            <div class="stat-icon" :style="{ background: stat.bgColor }">
              <span v-html="stat.icon"></span>
            </div>
            <div class="stat-content">
              <span class="stat-value">{{ stat.value }}</span>
              <span class="stat-label">{{ stat.label }}</span>
            </div>
          </div>
        </div>
      </div>

      <!-- 快捷操作 -->
      <div class="quick-actions">
        <div class="action-item" @click="$router.push('/tasks/create')">
          <div class="action-icon add">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
          </div>
          <span>创建任务</span>
        </div>
        <div class="action-item" @click="$router.push('/tasks/batch-create')">
          <div class="action-icon batch">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/>
              <path d="M17 8l-5-5-5 5"/>
              <path d="M12 3v12"/>
            </svg>
          </div>
          <span>批量导入</span>
        </div>
        <div class="action-item" @click="$router.push('/requirements')">
          <div class="action-icon project">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
              <polyline points="14,2 14,8 20,8"/>
              <line x1="16" y1="13" x2="8" y2="13"/>
              <line x1="16" y1="17" x2="8" y2="17"/>
              <polyline points="10,9 9,9 8,9"/>
            </svg>
          </div>
          <span>需求列表</span>
        </div>
        <div class="action-item" @click="$router.push('/employees')">
          <div class="action-icon team">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/>
              <circle cx="9" cy="7" r="4"/>
              <path d="M23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/>
            </svg>
          </div>
          <span>团队成员</span>
        </div>
      </div>

      <!-- 指派给我的任务 -->
      <div class="tasks-section">
        <div class="section-header">
          <h2 class="section-title">待办任务</h2>
          <button class="see-all-btn" @click="$router.push('/tasks?type=2')">
            查看全部
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M9 18l6-6-6-6"/>
            </svg>
          </button>
        </div>

        <div class="task-list" v-if="assignedTasks.length > 0">
          <div
            v-for="task in assignedTasks"
            :key="task.id"
            class="task-card"
            @click="$router.push(`/tasks/${task.id}`)"
          >
            <div class="task-priority-bar" :class="`priority-${task.priority}`"></div>
            <div class="task-content">
              <div class="task-header">
                <span class="task-title">{{ task.title }}</span>
                <span class="priority-tag" :class="`priority-${task.priority}`">
                  {{ getPriorityText(task.priority) }}
                </span>
              </div>
              <div class="task-meta">
                <div class="meta-item">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                    <path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15"/>
                  </svg>
                  <span>{{ task.requirement_name }}</span>
                </div>
                <div class="meta-item deadline" :class="{ overdue: isOverdue(task.due_date) }" v-if="task.due_date">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                    <circle cx="12" cy="12" r="10"/>
                    <path d="M12 6v6l4 2"/>
                  </svg>
                  <span>{{ task.due_date }}</span>
                </div>
              </div>
            </div>
            <div class="task-arrow">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M9 18l6-6-6-6"/>
              </svg>
            </div>
          </div>
        </div>

        <div class="empty-state" v-else>
          <div class="empty-icon">✓</div>
          <p>暂无待办任务</p>
        </div>
      </div>
    </div>

    <!-- 底部导航 -->
    <TabBar />
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useUserStore } from '@/stores/user'
import { useTaskStore } from '@/stores/task'
import { useNotificationStore } from '@/stores/notification'
import TabBar from '@/components/TabBar.vue'

const userStore = useUserStore()
const taskStore = useTaskStore()
const notificationStore = useNotificationStore()

const taskStats = computed(() => taskStore.taskStat)
const unreadCount = computed(() => notificationStore.unreadCount)

const currentDay = ref('')
const currentWeek = ref('')
const currentYear = ref('')

const assignedTasks = ref([]);

const taskStatsList = computed(() => [
  {
    value: taskStats.value.pending,
    label: '待处理',
    bgColor: 'rgba(251, 146, 60, 0.15)',
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="#FB923C" stroke-width="1.5"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>'
  },
  {
    value: taskStats.value.inProgress,
    label: '进行中',
    bgColor: 'rgba(96, 165, 250, 0.15)',
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="#60A5FA" stroke-width="1.5"><path d="M12 2v4m0 12v4M4.93 4.93l2.83 2.83m8.48 8.48l2.83 2.83M2 12h4m12 0h4M4.93 19.07l2.83-2.83m8.48-8.48l2.83-2.83"/></svg>'
  },
  {
    value: taskStats.value.completed,
    label: '已完成',
    bgColor: 'rgba(74, 222, 128, 0.15)',
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="#4ADE80" stroke-width="1.5"><path d="M22 11.08V12a10 10 0 11-5.93-9.14"/><path d="M22 4L12 14.01l-3-3"/></svg>'
  },
  {
    value: taskStats.value.total,
    label: '总任务',
    bgColor: 'rgba(167, 139, 250, 0.15)',
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="#A78BFA" stroke-width="1.5"><path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5"/></svg>'
  }
])

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const isOverdue = (date) => {
  if (!date) return false
  return new Date(date) < new Date()
}

onMounted(async () => {
  const now = new Date()
  currentDay.value = now.getDate()
  const weekDays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']
  currentWeek.value = weekDays[now.getDay()]
  currentYear.value = now.getFullYear() + '年' + (now.getMonth() + 1) + '月'

  if (!userStore.isLoggedIn) {
    userStore.setUserInfo({
      id: 1,
      nickname: '张三',
      phone: '13888888888'
    })
  }
  notificationStore.fetchNotifications();

  const tasks = await taskStore.fetchTasks({ type: '2' })
  assignedTasks.value = tasks.slice(0, 4)
})
</script>

<style scoped>
* {
  box-sizing: border-box;
}

.page-container {
  height: 100vh;
  height: 100dvh;
  background: linear-gradient(135deg, #F8FAFC 0%, #F1F5F9 100%);
  color: #1E293B;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  overflow-x: hidden;
}

.navbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 56px 20px 20px;
}

.navbar-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.user-avatar-mini {
  width: 44px;
  height: 44px;
  border-radius: 14px;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 600;
  font-size: 16px;
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}

.greeting {
  display: flex;
  flex-direction: column;
}

.greeting-text {
  font-size: 13px;
  color: #64748B;
}

.user-name {
  font-size: 18px;
  font-weight: 700;
}

.navbar-right {
  display: flex;
  gap: 8px;
}

.nav-icon-btn {
  width: 44px;
  height: 44px;
  border-radius: 14px;
  background: white;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #64748B;
  position: relative;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
  transition: all 0.2s;
}

.nav-icon-btn:hover {
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.nav-icon-btn svg {
  width: 20px;
  height: 20px;
}

.notification-dot {
  position: absolute;
  top: 10px;
  right: 10px;
  width: 8px;
  height: 8px;
  background: #EF4444;
  border-radius: 50%;
}

.page-content {
  flex: 1;
  overflow-y: auto;
  -webkit-overflow-scrolling: touch;
}

.date-section {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0 20px;
  margin-bottom: 20px;
}

.date-display {
  display: flex;
  align-items: center;
  gap: 14px;
}

.date-day {
  font-size: 40px;
  font-weight: 800;
  background: linear-gradient(135deg, #1E293B, #64748B);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  line-height: 1;
}

.date-info {
  display: flex;
  flex-direction: column;
}

.date-week {
  font-size: 15px;
  color: #64748B;
}

.date-year {
  font-size: 13px;
  color: #94A3B8;
}

.stats-card {
  background: white;
  border-radius: 20px;
  padding: 20px;
  margin: 0 20px 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04), 0 1px 3px rgba(0, 0, 0, 0.04);
}

.stats-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 18px;
}

.stats-title {
  font-size: 17px;
  font-weight: 700;
  color:#1E293B
}

.stats-period {
  font-size: 13px;
  color: #94A3B8;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
}

.stat-item {
  background: #F8FAFC;
  border-radius: 14px;
  padding: 14px 8px;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  gap: 8px;
}

.stat-icon {
  width: 36px;
  height: 36px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.stat-icon :deep(svg) {
  width: 18px;
  height: 18px;
}

.stat-value {
  font-size: 22px;
  font-weight: 700;
}

.stat-label {
  font-size: 11px;
  color: #64748B;
}

.quick-actions {
  display: flex;
  gap: 8px;
  padding: 0 16px;
  margin-bottom: 20px;
}

.action-item {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 14px 4px;
  background: white;
  border-radius: 14px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.03);
  transition: all 0.3s;
  cursor: pointer;
}

.action-item:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.06);
}

.action-icon {
  width: 42px;
  height: 42px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.action-icon svg {
  width: 20px;
  height: 20px;
}

.action-icon.add {
  background: rgba(102, 126, 234, 0.15);
  color: #667EEA;
}

.action-icon.batch {
  background: rgba(167, 139, 250, 0.15);
  color: #A78BFA;
}

.action-icon.project {
  background: rgba(74, 222, 128, 0.15);
  color: #4ADE80;
}

.action-icon.team {
  background: rgba(251, 146, 60, 0.15);
  color: #FB923C;
}

.action-item span {
  font-size: 11px;
  color: #64748B;
}

.tasks-section {
  padding: 0 20px;
  padding-bottom:80px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 14px;
}

.section-title {
  font-size: 17px;
  font-weight: 700;
  color:#1E293B
}

.see-all-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 13px;
  color: #94A3B8;
  background: none;
}

.see-all-btn svg {
  width: 16px;
  height: 16px;
}

.task-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.task-card {
  background: white;
  border-radius: 16px;
  padding: 16px;
  display: flex;
  align-items: center;
  gap: 14px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.03);
  transition: all 0.3s;
  cursor: pointer;
  overflow: hidden;
}

.task-card:hover {
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.06);
}

.task-priority-bar {
  width: 4px;
  height: 48px;
  border-radius: 2px;
  flex-shrink: 0;
}

.task-priority-bar.priority-1 { background: #94A3B8; }
.task-priority-bar.priority-2 { background: #60A5FA; }
.task-priority-bar.priority-3 { background: #FB923C; }
.task-priority-bar.priority-4 { background: #EF4444; }

.task-content {
  flex: 1;
  min-width: 0;
}

.task-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 8px;
  margin-bottom: 8px;
}

.task-title {
  font-size: 15px;
  font-weight: 600;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.priority-tag {
  font-size: 11px;
  padding: 3px 8px;
  border-radius: 6px;
  flex-shrink: 0;
}

.priority-tag.priority-1 { background: #F1F5F9; color: #64748B; }
.priority-tag.priority-2 { background: #EFF6FF; color: #3B82F6; }
.priority-tag.priority-3 { background: #FFFBEB; color: #F59E0B; }
.priority-tag.priority-4 { background: #FEF2F2; color: #EF4444; }

.task-meta {
  display: flex;
  gap: 12px;
  overflow: hidden;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 11px;
  color: #94A3B8;
  white-space: nowrap;
}

.meta-item svg {
  width: 14px;
  height: 14px;
}

.meta-item.deadline.overdue {
  color: #EF4444;
}

.task-arrow {
  color: #CBD5E1;
}

.task-arrow svg {
  width: 18px;
  height: 18px;
}

.empty-state {
  text-align: center;
  padding: 40px 20px;
}

.empty-icon {
  width: 60px;
  height: 60px;
  margin: 0 auto 14px;
  border-radius: 50%;
  background: rgba(74, 222, 128, 0.15);
  color: #4ADE80;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
}

.empty-state p {
  color: #94A3B8;
  font-size: 14px;
}
</style>