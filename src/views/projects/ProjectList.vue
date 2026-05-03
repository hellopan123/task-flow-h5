<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">项目列表</span>
      <button class="add-btn" @click="showCreateDialog = true">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
          <path d="M12 5v14M5 12h14"/>
        </svg>
      </button>
    </div>

    <!-- 搜索栏 -->
    <div class="search-bar">
      <div class="search-input-wrapper">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/>
        </svg>
        <input
          v-model="searchKeyword"
          type="text"
          placeholder="搜索项目..."
          class="search-input"
          @input="handleSearch"
        />
      </div>
    </div>

    <!-- 项目列表 -->
    <div class="project-list">
      <div v-if="projectStore.loading" class="loading-state">
        <van-loading type="spinner" size="24px">加载中...</van-loading>
      </div>
      <template v-else>
        <div v-if="filteredProjects.length === 0" class="empty-state">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M3 7V17C3 18.1046 3.89543 19 5 19H19C20.1046 19 21 18.1046 21 17V9C21 7.89543 20.1046 7 19 7H13L11 5H5C3.89543 5 3 5.89543 3 7Z"/>
          </svg>
          <span>暂无项目</span>
        </div>
        <div
          v-for="project in filteredProjects"
          :key="project.id"
          class="project-card"
          @click="$router.push(`/projects/${project.id}`)"
        >
          <div class="card-header">
            <div class="project-icon">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M3 7V17C3 18.1046 3.89543 19 5 19H19C20.1046 19 21 18.1046 21 17V9C21 7.89543 20.1046 7 19 7H13L11 5H5C3.89543 5 3 5.89543 3 7Z"/>
              </svg>
            </div>
            <div class="project-info">
              <div class="project-name">{{ project.project_name }}</div>
              <div class="project-desc">{{ project.description }}</div>
            </div>
          </div>
          <div class="card-footer">
            <div class="project-meta">
              <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/></svg> {{ project.member_count }}人</span>
              <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15"/></svg> {{ project.requirement_count }}需求</span>
            </div>
            <div class="progress-wrapper">
              <div class="progress-bar">
                <div class="progress-fill" :style="{ width: project.progress + '%' }"></div>
              </div>
              <span class="progress-text">{{ project.progress }}%</span>
            </div>
          </div>
        </div>
      </template>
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
            <input v-model="newProject.project_name" type="text" placeholder="请输入项目名称" maxlength="200" />
          </div>
          <!-- <div class="form-item">
            <label>项目编码 *</label>
            <input v-model="newProject.project_code" type="text" placeholder="请输入项目编码" maxlength="50" />
          </div> -->
          <div class="form-item">
            <label>开始时间</label>
            <div class="date-input" @click="openCalendar('start')">
              {{ newProject.start_date || '请选择开始时间' }}
            </div>
          </div>
          <div class="form-item">
            <label>结束时间</label>
            <div class="date-input" @click="openCalendar('end')">
              {{ newProject.end_date || '请选择结束时间' }}
            </div>
          </div>
          <div class="form-item">
            <label>项目描述</label>
            <textarea v-model="newProject.description" placeholder="请输入项目描述" rows="3"></textarea>
          </div>
        </div>
        <div class="dialog-footer">
          <button class="btn-cancel" @click="showCreateDialog = false">取消</button>
          <button class="btn-confirm" :disabled="submitting" @click="handleCreateProject">
            {{ submitting ? '创建中...' : '创建' }}
          </button>
        </div>
      </div>
    </div>

    <!-- 日历组件 -->
    <van-calendar
      v-model:show="showCalendar"
      :min-date="minDate"
      :show-confirm="false"
      @confirm="onConfirmDate"
    />

    <!-- 底部导航 -->
    <TabBar />
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useProjectStore } from '@/stores/project'
import TabBar from '@/components/TabBar.vue'
import { showToast, showLoadingToast, showSuccessToast,showFailToast,Calendar} from 'vant'

const projectStore = useProjectStore()

const searchKeyword = ref('')
const showCreateDialog = ref(false)
const submitting = ref(false)
const newProject = ref({
  project_name: '',
  project_code: '',
  description: '',
  start_date: '',
  end_date: ''
})

// 日历相关状态
const showCalendar = ref(false)
const calendarType = ref('start') // 'start' 或 'end'
const minDate = new Date()

const projects = computed(() => projectStore.projects)

// 防抖函数
const debounce = (fn, delay = 300) => {
  let timer = null
  return (...args) => {
    if (timer) clearTimeout(timer)
    timer = setTimeout(() => fn(...args), delay)
  }
}

// 搜索项目
const handleSearch = debounce(() => {
  projectStore.fetchProjects({ project_name: searchKeyword.value })
}, 500)

// 打开日历
const openCalendar = (type) => {
  calendarType.value = type
  showCalendar.value = true
}

// 确认选择日期
const onConfirmDate = (date) => {
  const formatDate = (d) => {
    const year = d.getFullYear()
    const month = String(d.getMonth() + 1).padStart(2, '0')
    const day = String(d.getDate()).padStart(2, '0')
    return `${year}-${month}-${day}`
  }

  if (calendarType.value === 'start') {
    newProject.value.start_date = formatDate(date)
  } else {
    newProject.value.end_date = formatDate(date)
  }
  showCalendar.value = false
}

// 搜索已由后端处理，直接使用 projects
const filteredProjects = computed(() => projects.value)

// 处理创建项目
const handleCreateProject = async () => {
  if (submitting.value) return

  if (!newProject.value.project_name) {
    showToast('请输入项目名称')
    return
  }


  submitting.value = true
  try {
    showLoadingToast({ message: '创建中...', forbidClick: true })
    await projectStore.createProject(newProject.value)
    showSuccessToast('创建成功');
    showCreateDialog.value = false
    newProject.value = { project_name: '', project_code: '', description: '', start_date: '', end_date: '' }
  } catch (err) {
    showFailToast(err.message || '创建失败')
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  projectStore.fetchProjects()
})
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #F8FAFC;
  padding-bottom: 80px;
}

.navbar {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 16px 20px;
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
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 10px;
  background: rgba(255, 255, 255, 0.2);
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}

.add-btn svg {
  width: 20px;
  height: 20px;
}

.search-bar {
  padding: 16px;
  background: white;
}

.search-input-wrapper {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #F8FAFC;
  border-radius: 14px;
  padding: 0 16px;
}

.search-input-wrapper svg {
  width: 18px;
  height: 18px;
  color: #94A3B8;
}

.search-input {
  flex: 1;
  padding: 14px 0;
  font-size: 14px;
  background: transparent;
  color: #1E293B;
}

.search-input::placeholder {
  color: #94A3B8;
}

.project-list {
  padding: 16px;
}

.loading-state,
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 60px 20px;
  color: #94A3B8;
  gap: 12px;
}

.empty-state svg {
  width: 64px;
  height: 64px;
  opacity: 0.5;
}

.empty-state span {
  font-size: 14px;
}

.project-card {
  background: white;
  border-radius: 18px;
  padding: 18px;
  margin-bottom: 14px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
  cursor: pointer;
  transition: all 0.3s;
}

.project-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);
}

.card-header {
  display: flex;
  gap: 14px;
  margin-bottom: 14px;
}

.project-icon {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.project-icon svg {
  width: 24px;
  height: 24px;
  stroke: white;
}

.project-info {
  flex: 1;
  min-width: 0;
}

.project-name {
  font-size: 16px;
  font-weight: 700;
  color: #1E293B;
  margin-bottom: 4px;
}

.project-desc {
  font-size: 13px;
  color: #94A3B8;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.project-meta {
  display: flex;
  gap: 14px;
}

.project-meta span {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #94A3B8;
}

.project-meta svg {
  width: 14px;
  height: 14px;
}

.progress-wrapper {
  display: flex;
  align-items: center;
  gap: 10px;
}

.progress-bar {
  width: 80px;
  height: 6px;
  background: #F1F5F9;
  border-radius: 3px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667EEA, #764BA2);
  border-radius: 3px;
}

.progress-text {
  font-size: 12px;
  color: #64748B;
  font-weight: 600;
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
  border-radius: 24px 24px 0 0;
  max-height: 80vh;
  overflow-y: auto;
}

.dialog-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px 20px 16px;
  border-bottom: 1px solid #F1F5F9;
  font-size: 18px;
  font-weight: 700;
}

.close-btn {
  font-size: 24px;
  color: #94A3B8;
}

.dialog-body {
  padding: 20px;
}

.form-item {
  margin-bottom: 18px;
}

.form-item label {
  display: block;
  margin-bottom: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #475569;
}

.form-item input,
.form-item textarea {
  width: 100%;
  padding: 14px 16px;
  border: 2px solid #F1F5F9;
  border-radius: 14px;
  font-size: 14px;
  background: #F8FAFC;
  color: #1E293B;
  transition: all 0.3s;
}

.form-item input:focus,
.form-item textarea:focus {
  border-color: #667EEA;
  background: white;
}

.date-input {
  padding: 14px 16px;
  border: 2px solid #F1F5F9;
  border-radius: 14px;
  font-size: 14px;
  background: #F8FAFC;
  color: #1E293B;
  cursor: pointer;
  transition: all 0.3s;
}

.date-input:active {
  border-color: #667EEA;
  background: white;
}

.date-input:empty::before,
.date-input:not(:empty):empty::before {
  color: #94A3B8;
}

.dialog-footer {
  display: flex;
  gap: 12px;
  padding: 16px 20px 24px;
}

.btn-cancel, .btn-confirm {
  flex: 1;
  padding: 14px;
  border-radius: 14px;
  font-size: 15px;
  font-weight: 600;
}

.btn-cancel {
  background: #F8FAFC;
  color: #64748B;
}

.btn-confirm {
  background: linear-gradient(135deg, #667EEA, #764BA2);
  color: white;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.3);
}

.btn-confirm:disabled {
  background: #c4c4c4;
  box-shadow: none;
  cursor: not-allowed;
}
</style>