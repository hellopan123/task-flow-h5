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
      <button class="add-btn" v-if="projectId" @click="showCreateDialog = true">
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
          @input="handleSearch"
        />
      </div>
      <div class="filter-select-wrapper" @click="showStatusPicker = true">
        <div class="filter-select">
          {{ statusOptions.find(s => s.value === filterStatus)?.label || '全部状态' }}
        </div>
        <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M6 9l6 6 6-6"/>
        </svg>
      </div>
    </div>

    <!-- 状态选择器 -->
    <van-popup v-model:show="showStatusPicker" position="bottom" round>
      <van-picker
        :columns="statusColumns"
        @confirm="onStatusConfirm"
        @cancel="showStatusPicker = false"
      />
    </van-popup>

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
        <h3 class="req-name">{{ req.requirement_name }}</h3>
        <div class="req-info-row">
          <div class="req-code">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
              <polyline points="14,2 14,8 20,8"/>
            </svg>
            {{ req.requirement_code || '暂无编码' }}
          </div>
          <div class="req-dates" v-if="req.start_date || req.end_date">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/>
              <line x1="16" y1="2" x2="16" y2="6"/>
              <line x1="8" y1="2" x2="8" y2="6"/>
              <line x1="3" y1="10" x2="21" y2="10"/>
            </svg>
            {{ req.start_date || '?' }} ~ {{ req.end_date || '?' }}
          </div>
        </div>
        <div class="req-progress">
          <div class="progress-info">
            <span>任务进度</span>
            <span class="progress-text">{{ req.completed_task_count }}/{{ req.task_count }}</span>
          </div>
          <div class="progress-bar">
            <div class="progress-fill" :style="{ width: req.task_count > 0 ? req.completed_task_count / req.task_count * 100 + '%' : '0%' }"></div>
          </div>
        </div>
      </div>
    </div>
    <!-- 新建需求弹窗 -->
    <div class="dialog-overlay" v-if="showCreateDialog" @click="showCreateDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>新建需求</span>
          <button class="close-btn" @click="showCreateDialog = false">×</button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>需求名称 <span class="required">*</span></label>
            <input v-model="newRequirement.name" type="text" placeholder="请输入需求名称" maxlength="200" />
          </div>
          <div class="form-item">
            <label>优先级</label>
            <div class="priority-select">
              <div
                v-for="item in priorityOptions"
                :key="item.value"
                class="priority-option"
                :class="{ active: newRequirement.priority === item.value, [`priority-${item.value}`]: true }"
                @click="newRequirement.priority = item.value"
              >
                {{ item.label }}
              </div>
            </div>
          </div>
          <div class="form-item">
            <label>开始时间</label>
            <div class="date-input" @click="openCalendar('start')">
              {{ newRequirement.start_date || '请选择开始时间' }}
            </div>
          </div>
          <div class="form-item">
            <label>结束时间</label>
            <div class="date-input" @click="openCalendar('end')">
              {{ newRequirement.end_date || '请选择结束时间' }}
            </div>
          </div>
          <div class="form-item">
            <label>需求描述</label>
            <textarea v-model="newRequirement.description" placeholder="请输入需求描述" rows="3"></textarea>
          </div>
        </div>
        <div class="dialog-footer">
          <button class="btn-cancel" @click="showCreateDialog = false">取消</button>
          <button class="btn-confirm" :disabled="submitting" @click="handleCreateRequirement">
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
import { useRoute } from 'vue-router'
import { useRequirementStore } from '@/stores/requirement'
import { showToast, showLoadingToast, showSuccessToast, showFailToast } from 'vant'
import TabBar from '@/components/TabBar.vue'

const route = useRoute()
const requirementStore = useRequirementStore()
const projectId = route.params.id

const searchFocus = ref(false)
const searchKeyword = ref('')
const filterStatus = ref('')
const showCreateDialog = ref(false)
const submitting = ref(false)

// 状态选择器
const showStatusPicker = ref(false)
const statusOptions = [
  { value: '', label: '全部状态' },
  { value: '1', label: '待处理' },
  { value: '2', label: '进行中' },
  { value: '3', label: '已完成' },
  { value: '4', label: '已关闭' }
]
const statusColumns = statusOptions.map(s => ({ text: s.label, value: s.value }))

const onStatusConfirm = ({ selectedOptions }) => {
  filterStatus.value = selectedOptions[0].value
  showStatusPicker.value = false
  handleSearch()
}

// 防抖函数
const debounce = (fn, delay = 300) => {
  let timer = null
  return (...args) => {
    if (timer) clearTimeout(timer)
    timer = setTimeout(() => fn(...args), delay)
  }
}
// 搜索
const handleSearch = debounce(async () => {
  const params = { requirement_name: searchKeyword.value, status: filterStatus.value }
  if (projectId) {
    requirements.value = await requirementStore.fetchRequirementsByProject(projectId, params)
  } else {
    requirements.value = await requirementStore.fetchRequirements(params)
  }
}, 500)


// 日历相关状态
const showCalendar = ref(false)
const calendarType = ref('start')
const minDate = new Date()

const priorityOptions = [
  { value: 1, label: '低' },
  { value: 2, label: '中' },
  { value: 3, label: '高' },
  { value: 4, label: '紧急' }
]

const newRequirement = ref({
  name: '',
  priority: 2,
  start_date: '',
  end_date: '',
  description: ''
})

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
    newRequirement.value.start_date = formatDate(date)
  } else {
    newRequirement.value.end_date = formatDate(date)
  }
  showCalendar.value = false
}

const requirements = ref([])

const inProgressCount = computed(() => requirements.value.filter(r => r.status === 2).length)
const completedCount = computed(() => requirements.value.filter(r => r.status === 3).length)

const getPriorityText = (p) => ({ 1: '低', 2: '中', 3: '高', 4: '紧急' }[p] || '中')
const getStatusText = (s) => ({ 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')

// 创建需求
const handleCreateRequirement = async () => {
  if (!newRequirement.value.name) {
    showToast('请输入需求名称')
    return
  }

  // 如果没有项目ID，不允许创建
  if (!projectId) {
    showToast('请先选择项目')
    return
  }

  submitting.value = true
  try {
    showLoadingToast({ message: '创建中...', forbidClick: true })
    await requirementStore.createRequirement({
      project_id: projectId,
      requirement_name: newRequirement.value.name,
      priority: newRequirement.value.priority,
      start_date: newRequirement.value.start_date,
      end_date: newRequirement.value.end_date,
      description: newRequirement.value.description
    })
    showSuccessToast('创建成功')
    showCreateDialog.value = false
    newRequirement.value = { name: '', priority: 2, start_date: '', end_date: '', description: '' }
    // 刷新列表
    requirements.value = await requirementStore.fetchRequirementsByProject(projectId, {})
  } catch (err) {
    showFailToast(err.message || '创建失败')
  } finally {
    submitting.value = false
  }
}

onMounted(async () => {
  if (projectId) {
    requirements.value = await requirementStore.fetchRequirementsByProject(projectId, {})
  } else {
    requirements.value = await requirementStore.fetchRequirements({})
  }
})
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f8fafc;
  position: relative;
  padding-bottom: 80px;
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
  padding: 20px 16px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn {
  width: 36px;
  min-width: 36px;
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
  position: absolute;
  left: 50%;
  transform: translateX(-50%);
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.add-btn {
  min-width: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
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

.req-info-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 14px;
}

.req-code {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #999;
}

.req-code svg {
  width: 14px;
  height: 14px;
}

.req-dates {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #667eea;
}

.req-dates svg {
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

/* 新建需求弹窗样式 */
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
  max-height: 85vh;
  display: flex;
  flex-direction: column;
}

.dialog-header {
  flex-shrink: 0;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px 20px 16px;
  border-bottom: 1px solid #f1f5f9;
  font-size: 18px;
  font-weight: 700;
}

.close-btn {
  font-size: 24px;
  color: #94a3b8;
  background: none;
  border: none;
  cursor: pointer;
}

.dialog-body {
  flex: 1;
  padding: 20px;
  overflow-y: auto;
  max-height: calc(85vh - 140px);
}

.form-item {
  margin-bottom: 18px;
}

.form-item label {
  display: table;
  margin-bottom: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #475569;
}

.form-item input,
.form-item textarea {
  width: 100%;
  padding: 14px 16px;
  border: 2px solid #f1f5f9;
  border-radius: 14px;
  font-size: 14px;
  background: #f8fafc;
  color: #1e293b;
  transition: all 0.3s;
}

.form-item input:focus,
.form-item textarea:focus {
  border-color: #667eea;
  background: white;
}

.date-input {
  padding: 14px 16px;
  border: 2px solid #f1f5f9;
  border-radius: 14px;
  font-size: 14px;
  background: #f8fafc;
  color: #1e293b;
  cursor: pointer;
  transition: all 0.3s;
}

.date-input:active {
  border-color: #667eea;
  background: white;
}

.priority-select {
  display: flex;
  gap: 10px;
}

.priority-option {
  flex: 1;
  padding: 10px;
  text-align: center;
  border-radius: 10px;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s;
  border: 2px solid transparent;
}

.priority-option.priority-1 {
  background: #f5f5f5;
  color: #8c8c8c;
}

.priority-option.priority-2 {
  background: #e6f7ff;
  color: #1890ff;
}

.priority-option.priority-3 {
  background: #fffbe6;
  color: #faad14;
}

.priority-option.priority-4 {
  background: #fff1f0;
  color: #f5222d;
}

.priority-option.active {
  border-color: currentColor;
}

.dialog-footer {
  flex-shrink: 0;
  display: flex;
  gap: 12px;
  padding: 16px 20px 24px;
  background: white;
  border-top: 1px solid #f1f5f9;
}

.btn-cancel, .btn-confirm {
  flex: 1;
  padding: 14px;
  border-radius: 14px;
  font-size: 15px;
  font-weight: 600;
  border: none;
  cursor: pointer;
}

.btn-cancel {
  background: #f8fafc;
  color: #64748b;
}

.btn-confirm {
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: white;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.3);
}

.btn-confirm:disabled {
  background: #c4c4c4;
  box-shadow: none;
  cursor: not-allowed;
}
.required{
  color:red;
}
</style>