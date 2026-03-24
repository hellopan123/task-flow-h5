<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">←</button>
      <span class="navbar-title">任务列表</span>
      <span class="add-btn" @click="showCreateMenu = true">+</span>
    </div>

    <!-- Tab切换 -->
    <div class="tab-switch">
      <div
        v-for="tab in tabs"
        :key="tab.value"
        class="tab-item"
        :class="{ active: currentTab === tab.value }"
        @click="currentTab = tab.value"
      >
        {{ tab.label }}
      </div>
    </div>

    <!-- 筛选 -->
    <div class="filter-bar">
      <select v-model="filterStatus" class="filter-select">
        <option value="">全部状态</option>
        <option value="1">待处理</option>
        <option value="2">进行中</option>
        <option value="3">已完成</option>
        <option value="4">已关闭</option>
      </select>
      <select v-model="filterPriority" class="filter-select">
        <option value="">全部优先级</option>
        <option value="1">低</option>
        <option value="2">中</option>
        <option value="3">高</option>
        <option value="4">紧急</option>
      </select>
      <input
        v-model="searchKeyword"
        type="text"
        placeholder="搜索任务..."
        class="search-input"
      />
    </div>

    <!-- 任务列表 -->
    <div class="task-list">
      <div
        v-for="task in filteredTasks"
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
          <span>关联需求: {{ task.requirement_name }}</span>
        </div>
        <div class="task-meta">
          <span v-if="task.owner_name">负责人: {{ task.owner_name }}</span>
          <span v-else class="unassigned">未指派</span>
          <span class="status-tag" :class="`status-${task.status}`">
            {{ getStatusText(task.status) }}
          </span>
          <span v-if="task.due_date">截止: {{ task.due_date }}</span>
        </div>
      </div>
    </div>

    <!-- 创建菜单 -->
    <div class="action-sheet" v-if="showCreateMenu" @click="showCreateMenu = false">
      <div class="action-content" @click.stop>
        <div class="action-item" @click="$router.push('/tasks/create'); showCreateMenu = false">
          <span>📝 创建单个任务</span>
        </div>
        <div class="action-item" @click="$router.push('/tasks/batch-create'); showCreateMenu = false">
          <span>📊 批量创建任务</span>
        </div>
        <div class="action-cancel" @click="showCreateMenu = false">取消</div>
      </div>
    </div>

    <!-- 底部导航 -->
    <div class="tabbar">
      <div class="tab-item" @click="$router.push('/home')">
        <span class="tab-icon">🏠</span>
        <span class="tab-label">首页</span>
      </div>
      <div class="tab-item" @click="$router.push('/projects')">
        <span class="tab-icon">📁</span>
        <span class="tab-label">项目</span>
      </div>
      <div class="tab-item active">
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
import { ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import { useTaskStore } from '@/stores/task'

const route = useRoute()
const taskStore = useTaskStore()

const tabs = [
  { label: '全部', value: 'all' },
  { label: '我发布的', value: 'published' },
  { label: '指派给我', value: 'assigned' }
]

const currentTab = ref(route.query.type || 'all')
const filterStatus = ref('')
const filterPriority = ref('')
const searchKeyword = ref('')
const showCreateMenu = ref(false)

const filteredTasks = computed(() => {
  let tasks = taskStore.fetchTasks({ type: currentTab.value })

  if (filterStatus.value) {
    tasks = tasks.filter(t => t.status === Number(filterStatus.value))
  }
  if (filterPriority.value) {
    tasks = tasks.filter(t => t.priority === Number(filterPriority.value))
  }
  if (searchKeyword.value) {
    tasks = tasks.filter(t => t.title.includes(searchKeyword.value))
  }

  return tasks
})

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const getStatusText = (status) => {
  const map = { 0: '未指派', 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }
  return map[status] || '待处理'
}
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f5f5f5;
  padding-bottom: 70px;
}

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid #eee;
}

.back-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }
.add-btn { font-size: 24px; color: #1890ff; }

.tab-switch {
  display: flex;
  background: white;
  padding: 0 16px;
  border-bottom: 1px solid #eee;
}

.tab-item {
  padding: 12px 16px;
  font-size: 14px;
  color: #666;
  cursor: pointer;
  border-bottom: 2px solid transparent;
}

.tab-item.active {
  color: #1890ff;
  border-bottom-color: #1890ff;
}

.filter-bar {
  display: flex;
  gap: 8px;
  padding: 12px 16px;
  background: white;
  flex-wrap: wrap;
}

.filter-select, .search-input {
  padding: 8px 12px;
  border-radius: 6px;
  background: #f5f5f5;
  font-size: 13px;
}

.search-input {
  flex: 1;
  min-width: 100px;
}

.task-list {
  padding: 12px 16px;
}

.task-card {
  background: white;
  border-radius: 12px;
  padding: 14px;
  margin-bottom: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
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
}

.priority-1 { background: #f0f0f0; color: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }

.task-title {
  font-size: 15px;
  font-weight: 500;
}

.task-info {
  font-size: 13px;
  color: #666;
  margin-bottom: 8px;
}

.task-meta {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #999;
}

.unassigned { color: #faad14; }

.status-tag {
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 11px;
}

.status-0 { background: #fffbe6; color: #faad14; }
.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.action-sheet {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1000;
}

.action-content {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  background: white;
  border-radius: 16px 16px 0 0;
}

.action-item {
  padding: 16px;
  text-align: center;
  border-bottom: 1px solid #eee;
}

.action-cancel {
  padding: 16px;
  text-align: center;
  color: #999;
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
  z-index: 100;
}

.tab-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

.tab-item.active { color: #1890ff; }
.tab-icon { font-size: 20px; }
.tab-label { font-size: 12px; }
</style>