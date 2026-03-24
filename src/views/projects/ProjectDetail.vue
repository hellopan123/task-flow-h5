<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">{{ project?.project_name || '项目详情' }}</span>
      <span class="more-btn">⋮</span>
    </div>

    <!-- 项目信息 -->
    <div class="project-info" v-if="project">
      <div class="info-item">
        <span class="info-label">📋 描述</span>
        <span class="info-value">{{ project.description || '暂无描述' }}</span>
      </div>
      <div class="info-item">
        <span class="info-label">📅 周期</span>
        <span class="info-value">{{ project.start_date }} ~ {{ project.end_date }}</span>
      </div>
      <div class="info-item">
        <span class="info-label">👤 负责人</span>
        <span class="info-value">张三</span>
      </div>
      <div class="info-item">
        <span class="info-label">📊 进度</span>
        <div class="progress-wrapper">
          <div class="progress-bar">
            <div class="progress-fill" :style="{ width: project.progress + '%' }"></div>
          </div>
          <span>{{ project.progress }}%</span>
        </div>
      </div>
    </div>

    <!-- 项目成员 -->
    <div class="section">
      <div class="section-header">
        <span class="section-title">👥 成员 (5)</span>
        <span class="add-btn">+ 添加</span>
      </div>
      <div class="member-list">
        <div class="member-avatar" v-for="i in 5" :key="i">👤</div>
      </div>
    </div>

    <!-- 需求列表 -->
    <div class="section">
      <div class="section-header">
        <span class="section-title">📝 需求 (10)</span>
        <span class="add-btn" @click="$router.push(`/projects/${id}/requirements`)">+ 新建</span>
      </div>
      <div class="requirement-list">
        <div
          class="requirement-card"
          v-for="req in requirements"
          :key="req.id"
          @click="$router.push(`/projects/${id}/requirements/${req.id}`)"
        >
          <div class="req-header">
            <span class="priority-tag" :class="`priority-${req.priority}`">
              {{ getPriorityText(req.priority) }}
            </span>
            <span class="req-name">{{ req.name }}</span>
          </div>
          <div class="req-meta">
            <span>任务: {{ req.task_count }}/{{ req.total }}</span>
            <div class="progress-bar mini">
              <div class="progress-fill" :style="{ width: req.progress + '%' }"></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 底部导航 -->
    <div class="tabbar">
      <div class="tab-item" @click="$router.push('/home')">
        <span class="tab-icon">🏠</span>
        <span class="tab-label">首页</span>
      </div>
      <div class="tab-item active">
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
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useProjectStore } from '@/stores/project'

const route = useRoute()
const projectStore = useProjectStore()
const id = route.params.id

const project = ref(null)

const requirements = ref([
  { id: 1, name: '用户模块', priority: 3, task_count: 5, total: 10, progress: 50 },
  { id: 2, name: '商品模块', priority: 2, task_count: 3, total: 3, progress: 100 },
  { id: 3, name: '订单模块', priority: 3, task_count: 2, total: 8, progress: 25 },
  { id: 4, name: '支付模块', priority: 4, task_count: 0, total: 5, progress: 0 }
])

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

onMounted(() => {
  project.value = projectStore.getProjectById(id)
})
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

.back-btn {
  font-size: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
}

.more-btn {
  font-size: 20px;
}

.project-info {
  background: white;
  margin: 12px 16px;
  border-radius: 12px;
  padding: 16px;
}

.info-item {
  margin-bottom: 12px;
}

.info-item:last-child {
  margin-bottom: 0;
}

.info-label {
  font-size: 14px;
  color: #999;
  margin-right: 8px;
}

.info-value {
  font-size: 14px;
  color: #333;
}

.progress-wrapper {
  display: flex;
  align-items: center;
  gap: 12px;
}

.progress-bar {
  flex: 1;
  height: 6px;
  background: #f0f0f0;
  border-radius: 3px;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea, #764ba2);
}

.progress-bar.mini {
  width: 60px;
}

.section {
  background: white;
  margin: 0 16px 12px;
  border-radius: 12px;
  padding: 16px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.section-title {
  font-size: 15px;
  font-weight: 600;
}

.add-btn {
  color: #1890ff;
  font-size: 14px;
}

.member-list {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.member-avatar {
  width: 40px;
  height: 40px;
  background: #f0f0f0;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 20px;
}

.requirement-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.requirement-card {
  padding: 12px;
  background: #f9f9f9;
  border-radius: 8px;
}

.req-header {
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

.req-name {
  font-size: 14px;
  font-weight: 500;
}

.req-meta {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 12px;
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

.tab-item.active {
  color: #1890ff;
}

.tab-icon { font-size: 20px; }
.tab-label { font-size: 12px; }
</style>