<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">{{ requirement?.name || '需求详情' }}</span>
      <span class="more-btn">⋮</span>
    </div>

    <div class="detail-content" v-if="requirement">
      <div class="info-card">
        <div class="info-row">
          <span class="label">需求编码</span>
          <span>{{ requirement.code }}</span>
        </div>
        <div class="info-row">
          <span class="label">优先级</span>
          <span class="priority-tag" :class="`priority-${requirement.priority}`">
            {{ getPriorityText(requirement.priority) }}
          </span>
        </div>
        <div class="info-row">
          <span class="label">状态</span>
          <span class="status-tag" :class="`status-${requirement.status}`">
            {{ getStatusText(requirement.status) }}
          </span>
        </div>
        <div class="info-row">
          <span class="label">负责人</span>
          <span>张三</span>
        </div>
        <div class="info-row">
          <span class="label">周期</span>
          <span>2024-01-01 ~ 2024-03-01</span>
        </div>
        <div class="info-row">
          <span class="label">描述</span>
          <span>需求描述内容...</span>
        </div>
      </div>

      <div class="task-section">
        <div class="section-header">
          <span class="section-title">📝 关联任务 ({{ tasks.length }})</span>
          <span class="export-btn" @click="handleExport">📥 导出</span>
        </div>

        <div class="task-list">
          <div
            v-for="task in tasks"
            :key="task.id"
            class="task-item"
            @click="$router.push(`/tasks/${task.id}`)"
          >
            <div class="task-info">
              <span class="task-status" :class="`status-${task.status}`">
                {{ task.owner_name ? '已指派' : '未指派' }}
              </span>
              <span class="task-title">{{ task.title }}</span>
            </div>
            <div class="task-meta">
              <span>负责人: {{ task.owner_name || '-' }}</span>
              <span class="status-tag" :class="`status-${task.status}`">
                {{ getTaskStatusText(task.status) }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()

const requirement = ref({
  id: 1,
  name: '用户模块',
  code: 'REQ001',
  priority: 3,
  status: 2,
  description: '实现用户注册、登录、个人资料等功能'
})

const tasks = ref([
  { id: 1, title: '完成用户登录功能', owner_name: '李四', status: 2 },
  { id: 2, title: '实现用户注册功能', owner_name: '李四', status: 1 },
  { id: 3, title: '个人资料编辑功能', owner_name: '王五', status: 1 }
])

const getPriorityText = (p) => ({ 1: '低', 2: '中', 3: '高', 4: '紧急' }[p] || '中')
const getStatusText = (s) => ({ 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')
const getTaskStatusText = (s) => ({ 0: '未指派', 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')

const handleExport = () => {
  alert('导出任务列表为Excel文件')
}
</script>

<style scoped>
.page-container { min-height: 100vh; background: #f5f5f5; }

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn, .more-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }

.detail-content { padding: 16px; }

.info-card {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
}

.info-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 0;
  border-bottom: 1px solid #f0f0f0;
}

.info-row:last-child { border: none; flex-direction: column; align-items: flex-start; gap: 8px; }

.label { color: #999; }

.priority-tag, .status-tag {
  font-size: 12px;
  padding: 4px 10px;
  border-radius: 4px;
}

.priority-1 { background: #f0f0f0; color: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.task-section {
  background: white;
  border-radius: 12px;
  padding: 16px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.section-title { font-size: 15px; font-weight: 600; }
.export-btn { color: #1890ff; font-size: 14px; }

.task-list { display: flex; flex-direction: column; gap: 10px; }

.task-item {
  padding: 12px;
  background: #f9f9f9;
  border-radius: 8px;
  cursor: pointer;
}

.task-info {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}

.task-status {
  font-size: 11px;
  padding: 2px 6px;
  border-radius: 4px;
  background: #fffbe6;
  color: #faad14;
}

.task-title { font-size: 14px; font-weight: 500; }

.task-meta {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #999;
}
</style>