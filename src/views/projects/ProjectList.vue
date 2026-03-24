<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">←</button>
      <span class="navbar-title">项目列表</span>
      <span class="add-btn" @click="showCreateDialog = true">+ 新建</span>
    </div>

    <!-- 搜索栏 -->
    <div class="search-bar">
      <input
        v-model="searchKeyword"
        type="text"
        placeholder="搜索项目..."
        class="search-input"
        @input="handleSearch"
      />
    </div>

    <!-- 项目列表 -->
    <div class="project-list">
      <div
        v-for="project in filteredProjects"
        :key="project.id"
        class="project-card"
        @click="$router.push(`/projects/${project.id}`)"
      >
        <div class="project-header">
          <span class="project-icon">🏢</span>
          <div class="project-info">
            <div class="project-name">{{ project.project_name }}</div>
            <div class="project-desc">{{ project.description }}</div>
          </div>
        </div>
        <div class="project-meta">
          <span>成员: {{ project.member_count }}人</span>
          <span>需求: {{ project.requirement_count }}</span>
        </div>
        <div class="project-progress">
          <div class="progress-bar">
            <div class="progress-fill" :style="{ width: project.progress + '%' }"></div>
          </div>
          <span class="progress-text">{{ project.progress }}%</span>
        </div>
      </div>
    </div>

    <!-- 新建项目弹窗 -->
    <div class="dialog-overlay" v-if="showCreateDialog" @click="showCreateDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>新建项目</span>
          <button class="close-btn" @click="showCreateDialog = false">×</button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>项目名称 *</label>
            <input v-model="newProject.project_name" type="text" placeholder="请输入项目名称" />
          </div>
          <div class="form-item">
            <label>项目编码</label>
            <input v-model="newProject.project_code" type="text" placeholder="请输入项目编码" />
          </div>
          <div class="form-item">
            <label>项目描述</label>
            <textarea v-model="newProject.description" placeholder="请输入项目描述" rows="3"></textarea>
          </div>
          <div class="form-item">
            <label>计划开始日期</label>
            <input v-model="newProject.start_date" type="date" />
          </div>
          <div class="form-item">
            <label>计划结束日期</label>
            <input v-model="newProject.end_date" type="date" />
          </div>
        </div>
        <div class="dialog-footer">
          <button class="btn-cancel" @click="showCreateDialog = false">取消</button>
          <button class="btn-confirm" @click="handleCreateProject">创建</button>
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
import { ref, computed, onMounted } from 'vue'
import { useProjectStore } from '@/stores/project'

const projectStore = useProjectStore()

const searchKeyword = ref('')
const showCreateDialog = ref(false)
const newProject = ref({
  project_name: '',
  project_code: '',
  description: '',
  start_date: '',
  end_date: ''
})

const projects = computed(() => projectStore.projects)

const filteredProjects = computed(() => {
  if (!searchKeyword.value) return projects.value
  return projects.value.filter(p =>
    p.project_name.includes(searchKeyword.value) ||
    p.project_code.includes(searchKeyword.value)
  )
})

const handleSearch = () => {
  // 搜索逻辑
}

const handleCreateProject = () => {
  if (!newProject.value.project_name) {
    alert('请输入项目名称')
    return
  }
  projectStore.createProject(newProject.value)
  showCreateDialog.value = false
  newProject.value = { project_name: '', project_code: '', description: '', start_date: '', end_date: '' }
}

onMounted(() => {
  projectStore.fetchProjects()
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
  color: #333;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
}

.add-btn {
  color: #1890ff;
  font-size: 15px;
}

.search-bar {
  padding: 12px 16px;
  background: white;
}

.search-input {
  width: 100%;
  padding: 10px 16px;
  border-radius: 20px;
  background: #f5f5f5;
  font-size: 14px;
}

.project-list {
  padding: 12px 16px;
}

.project-card {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  cursor: pointer;
}

.project-header {
  display: flex;
  gap: 12px;
  margin-bottom: 12px;
}

.project-icon {
  font-size: 28px;
}

.project-info {
  flex: 1;
}

.project-name {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 4px;
}

.project-desc {
  font-size: 13px;
  color: #666;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.project-meta {
  display: flex;
  gap: 16px;
  font-size: 13px;
  color: #999;
  margin-bottom: 12px;
}

.project-progress {
  display: flex;
  align-items: center;
  gap: 12px;
}

.progress-bar {
  flex: 1;
  height: 6px;
  background: #f0f0f0;
  border-radius: 3px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea, #764ba2);
  border-radius: 3px;
}

.progress-text {
  font-size: 13px;
  color: #666;
  min-width: 40px;
}

.dialog-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: flex-end;
  z-index: 1000;
}

.dialog-content {
  background: white;
  width: 100%;
  border-radius: 16px 16px 0 0;
  max-height: 80vh;
  overflow-y: auto;
}

.dialog-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px;
  border-bottom: 1px solid #eee;
  font-size: 17px;
  font-weight: 600;
}

.close-btn {
  font-size: 24px;
  color: #999;
}

.dialog-body {
  padding: 16px;
}

.form-item {
  margin-bottom: 16px;
}

.form-item label {
  display: block;
  margin-bottom: 8px;
  font-size: 14px;
  color: #333;
}

.form-item input,
.form-item textarea {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
}

.dialog-footer {
  display: flex;
  gap: 12px;
  padding: 16px;
  border-top: 1px solid #eee;
}

.btn-cancel, .btn-confirm {
  flex: 1;
  padding: 12px;
  border-radius: 8px;
  font-size: 15px;
}

.btn-cancel {
  background: #f5f5f5;
  color: #666;
}

.btn-confirm {
  background: #1890ff;
  color: white;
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