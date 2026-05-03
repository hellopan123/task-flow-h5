<template>
  <div class="page-container" @click="closeDropdowns">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">创建任务</span>
      <div class="placeholder"></div>
    </div>

    <div class="form-content">
      <div class="form-card">
        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5"/>
            </svg>
            任务标题 <span class="required">*</span>
          </label>
          <input
            v-model="taskForm.title"
            type="text"
            placeholder="请输入任务标题"
            class="form-input"
          />
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M4 19.5A2.5 2.5 0 016.5 17H20"/>
              <path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/>
            </svg>
            关联需求 <span class="required">*</span>
          </label>
          <div class="select-wrapper requirement-wrapper" @click.stop>
            <div class="form-select" :class="{ active: requirementDropdownOpen }" @click="toggleDropdown('requirement')">
              <input
                v-model="requirementSearch"
                type="text"
                class="select-input"
                :placeholder="taskForm.requirement_id ? '' : '搜索或选择需求...'"
                @focus="requirementDropdownOpen = true; ownerDropdownOpen = false"
                @input="requirementDropdownOpen = true"
                ref="requirementInput"
              />
              <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M6 9l6 6 6-6"/>
              </svg>
            </div>
            <div class="dropdown-panel" v-if="requirementDropdownOpen">
              <div class="dropdown-list">
                <div
                  v-for="opt in filteredRequirementOptions"
                  :key="opt.value"
                  class="dropdown-item"
                  :class="{ selected: taskForm.requirement_id === opt.value }"
                  @click="selectRequirement(opt.value, opt.label,opt.project_id)"
                >{{ opt.label }}</div>
                <div class="dropdown-empty" v-if="!filteredRequirementOptions.length">无匹配结果</div>
              </div>
            </div>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
              <circle cx="12" cy="7" r="4"/>
            </svg>
            负责人
          </label>
          <div class="select-wrapper owner-wrapper" @click.stop>
            <div class="form-select" :class="{ active: ownerDropdownOpen }" @click="toggleDropdown('owner')">
              <input
                v-model="ownerSearch"
                type="text"
                class="select-input"
                :placeholder="taskForm.owner_id ? '' : '搜索或选择负责人...'"
                @focus="ownerDropdownOpen = true; requirementDropdownOpen = false"
                @input="ownerDropdownOpen = true"
                ref="ownerInput"
              />
              <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M6 9l6 6 6-6"/>
              </svg>
            </div>
            <div class="dropdown-panel" v-if="ownerDropdownOpen">
              <div class="dropdown-list">
                <div
                  v-for="opt in filteredOwnerOptions"
                  :key="opt.value"
                  class="dropdown-item"
                  :class="{ selected: taskForm.owner_id === opt.value }"
                  @click="selectOwner(opt.value, opt.label)"
                >{{ opt.label }}</div>
                <div class="dropdown-empty" v-if="!filteredOwnerOptions.length">无匹配结果</div>
              </div>
            </div>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M12 2L2 7l10 5 10-5-10-5z"/>
              <path d="M2 17l10 5 10-5"/>
              <path d="M2 12l10 5 10-5"/>
            </svg>
            优先级
          </label>
          <div class="priority-options">
            <label
              v-for="p in priorities"
              :key="p.value"
              class="priority-option"
              :class="{ active: taskForm.priority === p.value }"
            >
              <input type="radio" v-model="taskForm.priority" :value="p.value" />
              <span class="priority-dot" :style="{ background: p.color }"></span>
              <span class="priority-label">{{ p.label }}</span>
            </label>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/>
              <line x1="16" y1="2" x2="16" y2="6"/>
              <line x1="8" y1="2" x2="8" y2="6"/>
              <line x1="3" y1="10" x2="21" y2="10"/>
            </svg>
            截止日期
          </label>
          <div class="date-input-wrapper" @click="openDatePicker">
            <input
              v-model="taskForm.due_date"
              type="text"
              class="form-input date-input"
              readonly
              placeholder="选择日期"
            />
            <svg class="date-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/>
              <line x1="16" y1="2" x2="16" y2="6"/>
              <line x1="8" y1="2" x2="8" y2="6"/>
              <line x1="3" y1="10" x2="21" y2="10"/>
            </svg>
            <span class="clear-btn" v-if="taskForm.due_date" @click.stop="clearDueDate">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <line x1="18" y1="6" x2="6" y2="18"/>
                <line x1="6" y1="6" x2="18" y2="18"/>
              </svg>
            </span>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
              <polyline points="14,2 14,8 20,8"/>
              <line x1="16" y1="13" x2="8" y2="13"/>
              <line x1="16" y1="17" x2="8" y2="17"/>
            </svg>
            任务描述
          </label>
          <textarea
            v-model="taskForm.description"
            placeholder="请输入任务描述..."
            class="form-textarea"
            rows="4"
          ></textarea>
        </div>
      </div>

      <button class="submit-btn" @click="handleSubmit" :disabled="submitting" >
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M5 12l5 5L20 7"/>
        </svg>
        {{ submitting ? '提交中...' : '提交任务' }}
      </button>
    </div>

    <!-- 日历组件 -->
    <van-calendar
      v-model:show="showDatePicker"
      :min-date="minDate"
      :show-confirm="false"
      @confirm="confirmDate"
    />
  </div>
</template>

<script setup>
import { ref, computed, nextTick, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useTaskStore } from '@/stores/task'
import { useRequirementStore } from '@/stores/requirement'
import {useEmployeeStore} from '@/stores/employee'
import {showLoadingToast,showToast,closeToast, showSuccessToast} from 'vant'

const router = useRouter()
const taskStore = useTaskStore()
const requirementStore = useRequirementStore()
const employeeStore = useEmployeeStore();

// 需求选项列表
const requirementOptions = ref([])
// 员工选项列表
const ownerOptions = ref([])
const submitting = ref(false);
const taskForm = ref({
  title: '',
  requirement_id: '',
  owner_id: '',
  priority: 2,
  due_date: '',
  description: '',
  project_id: 1,
  creator_id: 1
})

// 获取需求列表
const fetchRequirements = async () => {
  try {
    const data = await requirementStore.fetchRequirements()
    requirementOptions.value = data.map(item => ({
      value: item.id,
      label: `${item.project_name || ''} - ${item.requirement_name}`,
      project_id: item.project_id
    }))
  } catch (error) {
    console.error('获取需求列表失败:', error)
  }
}

// 获取员工列表
const fetchEmployees = async () => {
  try {
    const data = await employeeStore.fetchEmployees({ page: 1, limit: 100 })
    const list = data?.list || data || []
    ownerOptions.value = list.map(item => ({
      value: item.id,
      label: item.nickname || item.name || item.username
    }))
  } catch (error) {
    console.error('获取员工列表失败:', error)
  }
}

onMounted(() => {
  fetchRequirements()
  fetchEmployees()
})

const priorities = [
  { value: 1, label: '低', color: '#8c8c8c' },
  { value: 2, label: '中', color: '#1890ff' },
  { value: 3, label: '高', color: '#faad14' },
  { value: 4, label: '紧急', color: '#f5222d' }
]

const requirementDropdownOpen = ref(false)
const ownerDropdownOpen = ref(false)
const requirementSearch = ref('')
const ownerSearch = ref('')

// 日历相关
const showDatePicker = ref(false)
const minDate = new Date()

const openDatePicker = () => {
  closeDropdowns()
  showDatePicker.value = true
}

const confirmDate = (date) => {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  taskForm.value.due_date = `${year}-${month}-${day}`
  showDatePicker.value = false
}

const clearDueDate = () => {
  taskForm.value.due_date = ''
}

const filteredRequirementOptions = computed(() => {
  if (!requirementSearch.value) return requirementOptions.value
  const keyword = requirementSearch.value.toLowerCase()
  return requirementOptions.value.filter(opt => opt.label.toLowerCase().includes(keyword))
})

const filteredOwnerOptions = computed(() => {
  if (!ownerSearch.value) return ownerOptions.value
  const keyword = ownerSearch.value.toLowerCase()
  return ownerOptions.value.filter(opt => opt.label.toLowerCase().includes(keyword))
})

const closeDropdowns = () => {
  requirementDropdownOpen.value = false
  ownerDropdownOpen.value = false
}

const toggleDropdown = (type) => {
  if (type === 'requirement') {
    requirementDropdownOpen.value = !requirementDropdownOpen.value
    ownerDropdownOpen.value = false
    if (requirementDropdownOpen.value) {
      requirementSearch.value = getSelectedLabel(requirementOptions.value, taskForm.value.requirement_id)
      nextTick(() => {
        const input = document.querySelector('.requirement-wrapper .select-input')
        if (input) input.focus()
      })
    }
  } else {
    ownerDropdownOpen.value = !ownerDropdownOpen.value
    requirementDropdownOpen.value = false
    if (ownerDropdownOpen.value) {
      ownerSearch.value = getSelectedLabel(ownerOptions.value, taskForm.value.owner_id)
      nextTick(() => {
        const input = document.querySelector('.owner-wrapper .select-input')
        if (input) input.focus()
      })
    }
  }
}

const getSelectedLabel = (options, value) => {
  const opt = options.find(o => o.value === value)
  return opt ? opt.label : ''
}

const selectRequirement = (value, label,pro_id) => {
  taskForm.value.requirement_id = value
  taskForm.value.project_id = pro_id
  requirementSearch.value = label
  requirementDropdownOpen.value = false
}

const selectOwner = (value, label) => {
  taskForm.value.owner_id = value
  ownerSearch.value = label
  ownerDropdownOpen.value = false
}


// 处理提交
const handleSubmit = async () => {
  if (!taskForm.value.title) {
    showToast('请输入任务标题')
    return
  }
  if (!taskForm.value.requirement_id) {
    showToast('请选择关联需求')
    return
  }
  showLoadingToast({ message: '创建中...', forbidClick: true })
  submitting.value = true
  try{
    await taskStore.createTask(taskForm.value)
    showSuccessToast('提交成功');
  }finally{
    submitting.value = false
    // 延迟跳转
    setTimeout(()=>{
      router.back()
    },500);
  }
  
}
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
  height: 200px;
  pointer-events: none;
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
  width: 120px;
  height: 120px;
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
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

.placeholder {
  width: 36px;
}

.form-content {
  position: relative;
  z-index: 10;
  padding: 20px 16px;
}

.form-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.form-item {
  margin-bottom: 20px;
}

.form-item:last-of-type {
  margin-bottom: 0;
}

.form-item label {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 10px;
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.form-item label svg {
  width: 16px;
  height: 16px;
  color: #667eea;
}

.required {
  color: #f5222d;
}

.form-input {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  transition: all 0.3s;
}

.form-input:focus {
  border-color: #667eea;
  background: white;
  outline: none;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.date-input-wrapper {
  position: relative;
  display: flex;
  align-items: center;
}

.date-input {
  width: 100%;
  padding: 12px 40px 12px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  color: #333;
  transition: all 0.3s;
  cursor: pointer;
}

.date-input:focus {
  border-color: #667eea;
  background: white;
  outline: none;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.date-input::placeholder {
  color: #999;
}

.date-icon {
  position: absolute;
  right: 40px;
  width: 18px;
  height: 18px;
  color: #999;
  pointer-events: none;
}

.date-input::-webkit-calendar-picker-indicator {
  width: 24px;
  height: 24px;
  cursor: pointer;
  opacity: 0.6;
}

.date-input::-webkit-calendar-picker-indicator:hover {
  opacity: 1;
}

.date-placeholder {
  position: absolute;
  left: 16px;
  font-size: 14px;
  color: #999;
  pointer-events: none;
}

.clear-btn {
  position: absolute;
  right: 10px;
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: #999;
  transition: color 0.2s;
}

.clear-btn:hover {
  color: #666;
}

.clear-btn svg {
  width: 14px;
  height: 14px;
}

.select-wrapper {
  position: relative;
}

.form-select {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  cursor: text;
  color: #333;
  transition: all 0.2s;
}

.select-input {
  flex: 1;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
  color: #333;
  padding: 0;
}

.select-input::placeholder {
  color: #999;
}

.form-select.active, .form-select:active {
  border-color: #667eea;
  background: white;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.select-arrow {
  width: 16px;
  height: 16px;
  color: #999;
  transition: transform 0.2s;
  flex-shrink: 0;
  margin-left: 8px;
}

.form-select.active .select-arrow {
  transform: rotate(180deg);
  color: #667eea;
}

.dropdown-panel {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  right: 0;
  background: white;
  border-radius: 12px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
  z-index: 100;
  overflow: hidden;
  animation: dropdownIn 0.2s ease;
}

@keyframes dropdownIn {
  from {
    opacity: 0;
    transform: translateY(-8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.dropdown-item {
  padding: 12px 16px;
  font-size: 14px;
  color: #333;
  transition: all 0.15s;
}

.dropdown-item:active {
  background: #f5f5f5;
}

.dropdown-item.selected {
  color: #667eea;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
  font-weight: 500;
}

.dropdown-list {
  max-height: 240px;
  overflow-y: auto;
}

.dropdown-empty {
  padding: 20px;
  text-align: center;
  color: #999;
  font-size: 13px;
}

.form-textarea {
  width: 100%;
  padding: 14px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  resize: none;
  transition: all 0.3s;
  min-height: 100px;
}

.form-textarea:focus {
  border-color: #667eea;
  background: white;
  outline: none;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.priority-options {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.priority-option {
  flex: 1;
  min-width: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 10px 12px;
  background: #f5f5f5;
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.3s;
  border: 2px solid transparent;
}

.priority-option input {
  display: none;
}

.priority-option.active {
  background: white;
  border-color: #667eea;
  box-shadow: 0 2px 8px rgba(102, 126, 234, 0.2);
}

.priority-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.priority-label {
  font-size: 13px;
  font-weight: 500;
  color: #666;
}

.priority-option.active .priority-label {
  color: #333;
}

.submit-btn {
  width: 100%;
  padding: 16px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border-radius: 14px;
  font-size: 16px;
  font-weight: 600;
  margin-top: 24px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
  transition: all 0.3s;
}

.submit-btn:active {
  transform: scale(0.98);
}

.submit-btn svg {
  width: 20px;
  height: 20px;
}
</style>