<template>
  <div class="page-container" @click="closeEmployeeDropdown">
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
      <span class="navbar-title">任务详情</span>
      <button class="more-btn">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="1"/>
          <circle cx="19" cy="12" r="1"/>
          <circle cx="5" cy="12" r="1"/>
        </svg>
      </button>
    </div>

    <div class="detail-content" v-if="task">
      <!-- 任务标题卡片 -->
      <div class="task-header-card">
        <div class="task-priority" :class="`priority-${task.priority}`">
          <span class="priority-dot"></span>
          {{ getPriorityText(task.priority) }}
        </div>
        <h2 class="task-title">{{ task.title }}</h2>
        <div class="task-meta">
          <div class="meta-item">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M4 19.5A2.5 2.5 0 016.5 17H20"/>
              <path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/>
            </svg>
            <span>{{ task.requirement_info.requirement_name }}</span>
          </div>
        </div>
      </div>

      <!-- 状态进度条 -->
      <div class="status-progress">
        <div class="progress-step" :class="{ active: task.status >= 1, current: task.status === 1 }">
          <div class="step-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
            </svg>
          </div>
          <span class="step-label">待处理</span>
        </div>
        <div class="progress-line" :class="{ active: task.status >= 2 }"></div>
        <div class="progress-step" :class="{ active: task.status >= 2, current: task.status === 2 }">
          <div class="step-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <polyline points="12,6 12,12 16,14"/>
            </svg>
          </div>
          <span class="step-label">进行中</span>
        </div>
        <div class="progress-line" :class="{ active: task.status >= 3 }"></div>
        <div class="progress-step" :class="{ active: task.status >= 3, current: task.status === 3 }">
          <div class="step-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M22 11.08V12a10 10 0 11-5.93-9.14"/>
              <polyline points="22,4 12,14.01 9,11.01"/>
            </svg>
          </div>
          <span class="step-label">已完成</span>
        </div>
      </div>

      <!-- 任务信息 -->
      <div class="info-card">
        <div class="info-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <circle cx="12" cy="12" r="10"/>
            <line x1="12" y1="16" x2="12" y2="12"/>
            <line x1="12" y1="8" x2="12.01" y2="8"/>
          </svg>
          <span>任务信息</span>
        </div>
        <div class="info-list">
          <div class="info-row">
            <span class="info-label">当前状态</span>
            <span class="status-badge" :class="`status-${task.status}`">
              {{ getStatusText(task.status) }}
            </span>
          </div>
          <div class="info-row">
            <span class="info-label">负责人</span>
            <div class="info-value with-avatar" v-if="task.owner_info.nickname">
              <div class="avatar">{{ task.owner_info.nickname.charAt(0) }}</div>
              {{ task.owner_info.nickname }}
            </div>
            <span class="info-value unassigned" v-else>待指派</span>
          </div>
          <div class="info-row">
            <span class="info-label">创建人</span>
            <span class="info-value">{{ task.creator_info.nickname }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">截止日期</span>
            <span class="info-value" v-if="task.due_date">{{ task.due_date }}</span>
            <span class="info-value empty" v-else>未设置</span>
          </div>
          <div class="info-row">
            <span class="info-label">创建时间</span>
            <span class="info-value">{{ task.create_time }}</span>
          </div>
        </div>
      </div>

      <!-- 任务描述 -->
      <div class="section-card">
        <div class="section-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
            <polyline points="14,2 14,8 20,8"/>
            <line x1="16" y1="13" x2="8" y2="13"/>
            <line x1="16" y1="17" x2="8" y2="17"/>
          </svg>
          <span>任务描述</span>
        </div>
        <div class="description">{{ task.description || '暂无描述' }}</div>
      </div>

      <!-- 附件 -->
      <div class="section-card">
        <div class="section-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M21.44 11.05l-9.19 9.19a6 6 0 01-8.49-8.49l9.19-9.19a4 4 0 015.66 5.66l-9.2 9.19a2 2 0 01-2.83-2.83l8.49-8.48"/>
          </svg>
          <span>附件</span>
          <span class="count">{{ task.attachments?.length || 0 }}</span>
        </div>
        <!-- 附件图片展示 -->
        <div class="attachment-grid" v-if="task.attachments?.length > 0">
          <div
            class="attachment-item"
            v-for="(att, index) in task.attachments"
            :key="index"
            @click="openAttachmentPreview(att.file_url, index)"
          >
            <img :src="att.file_url" class="attachment-img" />
            <div class="attachment-overlay">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="zoom-icon">
                <circle cx="11" cy="11" r="8"/>
                <path d="M21 21l-4.35-4.35"/>
              </svg>
            </div>
          </div>
        </div>
        <div class="empty-attachments" v-else>
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
            <path d="M21.44 11.05l-9.19 9.19a6 6 0 01-8.49-8.49l9.19-9.19a4 4 0 015.66 5.66l-9.2 9.19a2 2 0 01-2.83-2.83l8.49-8.48"/>
          </svg>
          <span>暂无附件</span>
        </div>
      </div>

      <!-- 评论 -->
      <div class="section-card">
        <div class="section-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z"/>
          </svg>
          <span>评论</span>
          <span class="count">0</span>
        </div>
        <div class="comment-input">
          <input type="text" placeholder="添加评论..." />
          <button class="send-btn">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <line x1="22" y1="2" x2="11" y2="13"/>
              <polygon points="22,2 15,22 11,13 2,9"/>
            </svg>
          </button>
        </div>
      </div>

      <!-- 操作按钮 -->
      <div class="action-buttons">
        <button class="btn secondary" @click="openAssignDialog" v-if="showAssignBtn">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
            <circle cx="12" cy="7" r="4"/>
          </svg>
          指派
        </button>
        <button class="btn primary" @click="handleStart" v-if="showStartBtn" :disabled="isStartBtn">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <polygon points="5,3 19,12 5,21"/>
          </svg>
          开始
        </button>
        <button class="btn success" @click="showCompleteDialog = true" v-if="showCompleteBtn">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M22 11.08V12a10 10 0 11-5.93-9.14"/>
            <polyline points="22,4 12,14.01 9,11.01"/>
          </svg>
          完成
        </button>
        <button class="btn" @click="handleClose" v-if="showCloseBtn" :disabled="isClosing">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="10"/>
            <line x1="4.93" y1="4.93" x2="19.07" y2="19.07"/>
          </svg>
          关闭
        </button>
      </div>
    </div>

    <!-- 指派弹窗 -->
    <div class="dialog-overlay" v-if="showAssignDialog" @click="closeAssignDialog">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>指派任务</span>
          <button class="close-btn" @click="closeAssignDialog">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <line x1="18" y1="6" x2="6" y2="18"/>
              <line x1="6" y1="6" x2="18" y2="18"/>
            </svg>
          </button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
                <circle cx="12" cy="7" r="4"/>
              </svg>
              选择负责人 <span class="required">*</span>
            </label>
            <div class="select-wrapper" @click.stop>
              <div class="form-select" :class="{ active: employeeDropdownOpen }" @click="toggleEmployeeDropdown">
                <input
                  v-model="employeeSearch"
                  type="text"
                  class="select-input"
                  placeholder="搜索或选择负责人..."
                  @focus="employeeDropdownOpen = true"
                  @click="toggleEmployeeDropdown"
                />
                <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                  <path d="M6 9l6 6 6-6"/>
                </svg>
              </div>
            </div>
          </div>
        </div>
        <!-- 下拉框放在 dialog-body 外面，使用 fixed 定位 -->
        <div class="dropdown-panel fixed-dropdown" v-if="employeeDropdownOpen">
          <div class="dropdown-list">
            <div
              v-for="emp in filteredEmployees"
              :key="emp.value"
              class="dropdown-item"
              :class="{ selected: selectedEmployeeId == emp.value }"
              @click="selectEmployee(emp.value, emp.label)"
            >{{ emp.label }}</div>
            <div class="dropdown-empty" v-if="!filteredEmployees.length">无匹配结果</div>
          </div>
        </div>
        <div class="dialog-footer">
          <button class="cancel-btn" @click="closeAssignDialog">取消</button>
          <button class="confirm-btn" @click="handleAssign" :disabled="!selectedEmployeeId">确认指派</button>
        </div>
      </div>
    </div>

    <!-- 完成任务弹窗 -->
    <div class="dialog-overlay" v-if="showCompleteDialog" @click="showCompleteDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>完成任务</span>
          <button class="close-btn" @click="showCompleteDialog = false">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <line x1="18" y1="6" x2="6" y2="18"/>
              <line x1="6" y1="6" x2="18" y2="18"/>
            </svg>
          </button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                <circle cx="8.5" cy="8.5" r="1.5"/>
                <polyline points="21,15 16,10 5,21"/>
              </svg>
              上传图片
              <span class="required">*</span>
            </label>
            <div class="image-upload-area">
              <div class="image-box" v-for="(img, index) in uploadedImages" :key="index" @click="previewImage(index)">
                <img :src="img.file_url" class="preview-img" />
                <div class="img-overlay">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="zoom-icon">
                    <circle cx="11" cy="11" r="8"/>
                    <path d="M21 21l-4.35-4.35"/>
                  </svg>
                </div>
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="delete-btn" @click.stop="removeImage(index)">
                  <line x1="18" y1="6" x2="6" y2="18"/>
                  <line x1="6" y1="6" x2="18" y2="18"/>
                </svg>
              </div>
              <div class="upload-box" @click="triggerDataUpload" v-if="uploadedImages.length < 9">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/>
                  <polyline points="17,8 12,3 7,8"/>
                  <line x1="12" y1="3" x2="12" y2="15"/>
                </svg>
                <span>点击上传图片</span>
              </div>
              <input ref="completeDataFile" type="file" multiple accept=".jpg,.jpeg,.gif,.png,.webp" @change="handleFileChange" hidden />
            </div>
          </div>
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z"/>
              </svg>
              备注信息
            </label>
            <textarea class="form-textarea" rows="3" placeholder="请输入备注" v-model="completeRemark"></textarea>
          </div>
        </div>

        <div class="dialog-footer">
          <button class="cancel-btn" @click="showCompleteDialog = false" :disabled="isCompleting">取消</button>
          <button class="confirm-btn" @click="handleComplete" :disabled="isCompleting">确认完成</button>
        </div>
      </div>
     
    </div>
    <!-- 图片预览弹窗 -->
    <div class="preview-modal" v-if="showPreview" @click="closePreview">
      <button class="preview-close" @click="closePreview">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <line x1="18" y1="6" x2="6" y2="18"/>
          <line x1="6" y1="6" x2="18" y2="18"/>
        </svg>
      </button>
      <img :src="previewUrl" class="preview-full-image" />
    </div>

  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute ,useRouter} from 'vue-router'
import { useTaskStore } from '@/stores/task'
import { useUserStore } from '@/stores/user'
import { useEmployeeStore } from '@/stores/employee'
import TabBar from '@/components/TabBar.vue'
import { showToast, showSuccessToast } from 'vant'

const route = useRoute()
const router = useRouter();
const taskStore = useTaskStore()
const userStore = useUserStore()
const employeeStore = useEmployeeStore()

const task = ref(null)
const showAssignDialog = ref(false)
const showCompleteDialog = ref(false)

//完成任务上传图片
const completeDataFile = ref(null)
const uploadedImages = ref([])
const showPreview = ref(false)
const previewUrl = ref('')
const completeRemark = ref('')
const isCompleting = ref(false)
const isClosing = ref(false)
const isStartBtn = ref(false)

// 文件上传
const triggerDataUpload = () => completeDataFile.value.click()

// 处理图片选择
const handleFileChange = async (e) => {
  const files = Array.from(e.target.files)
  if (files.length === 0) return

  // 显示上传中提示
  showToast('上传中...')

  try {
    // 并行上传所有文件
    const uploadPromises = files.map(async (file) => {
      if (!file.type.startsWith('image/')) return null

      const result = await taskStore.uploadAttachment(task.value.id,file)

      // 假设返回结果包含 url 字段
      return result
    })

    const results = await Promise.all(uploadPromises)

    // 过滤掉无效结果并添加到数组
    results.forEach(img => {
      if (img) {
        uploadedImages.value.push(img)
      }
    })

    if (results.filter(r => r).length > 0) {
      showToast(`上传成功 ${results.filter(r => r).length} 张`)
    }
  } catch (error) {
    console.error('上传失败:', error)
    showToast('上传失败，请重试')
  }

  // 清空input，允许重复选择相同文件
  e.target.value = ''
}

// 删除图片
const removeImage = async(index) => {
  const img = uploadedImages.value[index]
  if (img) {
    // 请求接口删除记录
    await taskStore.deleteAttachment({id:img.id}).then(res => {
      if (res.success) {
        showToast('删除成功')
        URL.revokeObjectURL(img.url)
        uploadedImages.value.splice(index, 1)
      }
    })
  }
}

// 预览图片
const previewImage = (index) => {
  console.log('预览图片:', index)
  previewUrl.value = uploadedImages.value[index].file_url
  showPreview.value = true
}

// 关闭预览
const closePreview = () => {
  showPreview.value = false
}

// 打开附件预览
const openAttachmentPreview = (url, _index) => {
  previewUrl.value = url
  showPreview.value = true
}


//// 员工列表相关
const employeeOptions = ref([])
const employeeDropdownOpen = ref(false)
const employeeSearch = ref('')
const selectedEmployeeId = ref(null)


// 获取员工列表
const fetchEmployees = async () => {
  try {
    const data = await employeeStore.fetchEmployees({ page: 1, limit: 100 })
    const list = data?.list || data || []
    employeeOptions.value = list.map(item => ({
      value: item.id,
      label: item.nickname || item.name || item.username
    }))
  } catch (error) {
    console.error('获取员工列表失败:', error)
  }
}

// 过滤员工列表
const filteredEmployees = computed(() => {
  if (!employeeSearch.value) return employeeOptions.value
  const keyword = employeeSearch.value.toLowerCase()
  return employeeOptions.value; //filter(emp => emp.label.toLowerCase().includes(keyword))
})

// 选择员工
const selectEmployee = (value, label) => {
  selectedEmployeeId.value = value
  employeeSearch.value = label
  employeeDropdownOpen.value = false
}

// 关闭下拉
const closeEmployeeDropdown = () => {
  employeeDropdownOpen.value = false
}

// 切换员工下拉
const toggleEmployeeDropdown = () => {
  // 如果已经有选中的员工，同步搜索框的值
  if (selectedEmployeeId.value && !employeeDropdownOpen.value) {
    const emp = employeeOptions.value.find(e => e.value == selectedEmployeeId.value)
    if (emp) {
      employeeSearch.value = emp.label
    }
  }
  employeeDropdownOpen.value = !employeeDropdownOpen.value
}

// 当前登录用户ID
const currentUserId = computed(() => userStore.userInfo?.id)

// 状态说明：
// 0: 未指派
// 1: 待处理
// 2: 进行中
// 3: 已完成
// 4: 已关闭

// 判断是否显示指派按钮：发布者且状态为待处理
const showAssignBtn = computed(() => {
  if (!task.value || !currentUserId.value) return false
  return task.value.creator_id == currentUserId.value && task.value.status === 1
})

// 判断是否显示开始按钮：负责人且状态为待处理
const showStartBtn = computed(() => {
  if (!task.value || !currentUserId.value) return false
  return task.value.owner_id == currentUserId.value && task.value.status === 1
})

// 判断是否显示完成按钮：负责人且状态为进行中
const showCompleteBtn = computed(() => {
  if (!task.value || !currentUserId.value) return false
  return task.value.owner_id == currentUserId.value && task.value.status === 2
})

// 判断是否显示关闭按钮：发布者且状态为已完成
const showCloseBtn = computed(() => {
  if (!task.value || !currentUserId.value) return false
  return task.value.creator_id == currentUserId.value && task.value.status === 3
})

// 指派任务
const handleAssign = async () => {
  if (!selectedEmployeeId.value) {
    showToast('请选择负责人')
    return
  }
  // 更新任务的负责人
  task.value.owner_id = selectedEmployeeId.value
  task.value.status = 1 // 设置为待处理状态

  // 调用接口更新任务
  try {
    await taskStore.updateTaskOwner(task.value.id, selectedEmployeeId.value)
    showSuccessToast('指派成功')
    closeAssignDialog()
    
    // 刷新数据
    taskStore.getTaskById(task.value.id).then(data => {
      task.value = data
    })
  } catch (error) {
    showToast('指派失败：'+error.message)
  }
}

// 打开指派弹窗时初始化
const openAssignDialog = () => {
  // 如果已有负责人，显示在选择框中
  if (task.value && task.value.owner_id) {
    const emp = employeeOptions.value.find(e => e.value == task.value.owner_id)
    if (emp) {
      selectedEmployeeId.value = task.value.owner_id
      employeeSearch.value = emp.label
    }
  } else {
    // 没有负责人时重置
    selectedEmployeeId.value = null
    employeeSearch.value = ''
  }
  showAssignDialog.value = true
}

// 关闭指派弹窗时重置
const closeAssignDialog = () => {
  showAssignDialog.value = false
  employeeDropdownOpen.value = false
}

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const getStatusText = (status) => {
  const map = { 0: '未指派', 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }
  return map[status] || '待处理'
}

// 开始任务
const handleStart = async () => {
  
  // 防重复提交
  if (isStartBtn.value) return
  isStartBtn.value = true

  try {
    await taskStore.updateTaskStatus(task.value.id, 2)
    task.value.status = 2
  } catch (error) {
    showToast(error.message)
  } finally {
    setTimeout(() => {
      isStartBtn.value = false
    }, 500);
  } 
}

// 完成任务
const handleComplete = async () => {
  // 防重复提交
  if (isCompleting.value) return
  if (uploadedImages.value.length === 0) {
    showToast('请至少上传一张图片')
    return
  }
  isCompleting.value = true
  try {

    // 调用更新接口，传递状态、备注和图片信息
    await taskStore.updateTaskStatus(task.value.id, 3, {
      remark: completeRemark.value,
    })

    // 更新本地状态
    task.value.status = 3
    showCompleteDialog.value = false
    showToast('任务已完成')

    // 刷新当前页面数据
    router.go(0);

  } catch (error) {
    console.log(error.message)
    showToast(error.message)
  } finally {
    isCompleting.value = false
  }
}

const handleClose = async () => {
  // 防重复提交
  if (isClosing.value) return

  isClosing.value = true

  try {
    const res = await taskStore.updateTaskStatus(task.value.id, 4)
    if (res.success) {
      task.value.status = 4
      showToast('任务已关闭')
    }
  } catch (error) {
    console.log(error.message)
    showToast(error.message)
  } finally {
    isClosing.value = false
  }
}

onMounted(async() => {
  await Promise.all([
    taskStore.getTaskById(route.params.id).then(data => {
      task.value = data
    }),
    fetchEmployees()
  ])
})
</script>

<style scoped>
.page-container {
  min-height: calc(100vh - 72px);
  background: #f8fafc;
  padding-bottom: 80px;
  position: relative;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 320px;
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
  width: 200px;
  height: 200px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  top: -50px;
  right: -50px;
}

.blob-2 {
  width: 150px;
  height: 150px;
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  top: 150px;
  left: -50px;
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

.back-btn svg, .more-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.detail-content {
  position: relative;
  z-index: 10;
  padding: 16px;
}

.task-header-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.task-priority {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 500;
  padding: 4px 12px;
  border-radius: 20px;
  margin-bottom: 12px;
}

.priority-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.priority-1 { background: #f5f5f5; color: #8c8c8c; }
.priority-1 .priority-dot { background: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-2 .priority-dot { background: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-3 .priority-dot { background: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }
.priority-4 .priority-dot { background: #f5222d; }

.task-title {
  font-size: 18px;
  font-weight: 600;
  color: #333;
  margin: 0 0 12px;
  line-height: 1.4;
}

.task-meta {
  display: flex;
  gap: 16px;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #666;
}

.meta-item svg {
  width: 14px;
  height: 14px;
}

.status-progress {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.progress-step {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  position: relative;
  z-index: 1;
}

.step-icon {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: #f0f0f0;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s;
}

.step-icon svg {
  width: 18px;
  height: 18px;
  color: #999;
}

.progress-step.active .step-icon {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.progress-step.active .step-icon svg {
  color: white;
}

.progress-step.current .step-icon {
  transform: scale(1.1);
  box-shadow: 0 0 0 4px rgba(102, 126, 234, 0.2);
}

.step-label {
  font-size: 11px;
  color: #999;
}

.progress-step.active .step-label {
  color: #333;
  font-weight: 500;
}

.progress-line {
  flex: 1;
  height: 3px;
  background: #e8e8e8;
  margin: 0 -10px;
  margin-bottom: 24px;
  transition: all 0.3s;
}

.progress-line.active {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.info-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.info-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid #f0f0f0;
}

.info-header svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.info-list {
  display: flex;
  flex-direction: column;
}

.info-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 0;
  border-bottom: 1px solid #f5f5f5;
}

.info-row:last-child {
  border-bottom: none;
}

.info-label {
  font-size: 14px;
  color: #999;
}

.info-value {
  font-size: 14px;
  color: #333;
  font-weight: 500;
}

.info-value.empty {
  color: #ccc;
}

.info-value.unassigned {
  color: #faad14;
  font-weight: 500;
}

.info-value.with-avatar {
  display: flex;
  align-items: center;
  gap: 8px;
}

.avatar {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: 600;
}

.status-badge {
  padding: 4px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 500;
}

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.section-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin-bottom: 12px;
}

.section-header svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.section-header .count {
  font-size: 12px;
  color: #999;
  font-weight: 400;
  margin-left: auto;
}

.add-btn {
  font-size: 13px;
  color: #667eea;
  font-weight: 500;
  background: none;
  border: none;
  cursor: pointer;
}

.description {
  font-size: 14px;
  color: #666;
  line-height: 1.7;
  white-space: pre-wrap;
  word-break: break-word;
}

.empty-attachments {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 30px;
  color: #ccc;
}

.empty-attachments svg {
  width: 40px;
  height: 40px;
  margin-bottom: 8px;
}

.attachment-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 8px;
  margin-top: 12px;
}

.attachment-item {
  position: relative;
  aspect-ratio: 1;
  border-radius: 8px;
  overflow: hidden;
  cursor: pointer;
}

.attachment-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.attachment-overlay {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: opacity 0.3s;
}

.attachment-item:hover .attachment-overlay {
  opacity: 1;
}

.attachment-overlay .zoom-icon {
  width: 24px;
  height: 24px;
  color: white;
}

.comment-input {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #f5f5f5;
  border-radius: 24px;
  padding: 4px;
}

.comment-input input {
  flex: 1;
  padding: 10px 16px;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
}

.send-btn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.send-btn svg {
  width: 16px;
  height: 16px;
  color: white;
}

.action-buttons {
  display: flex;
  gap: 10px;
  padding: 16px;
  position: fixed;
  bottom: 0px;
  left: 0;
  right: 0;
  background: white;
  box-shadow: 0 -4px 20px rgba(0, 0, 0, 0.05);
  z-index: 50;
}

.btn {
  flex: 1;
  padding: 14px;
  border-radius: 12px;
  background: #f5f5f5;
  color: #333;
  font-size: 14px;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  border: none;
  cursor: pointer;
  transition: all 0.3s;
}

.btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.btn svg {
  width: 18px;
  height: 18px;
}

.btn.primary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}

.btn.success {
  background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(82, 196, 26, 0.3);
}

.btn.secondary {
  background: white;
  border: 1px solid #e8e8e8;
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
  animation: fadeIn 0.2s ease;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.dialog-content {
  background: white;
  width: 100%;
  height: 650px;
  border-radius: 20px 20px 0 0;
  animation: slideUp 0.3s ease;
}

@keyframes slideUp {
  from { transform: translateY(100%); }
  to { transform: translateY(0); }
}

.dialog-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  border-bottom: 1px solid #f0f0f0;
  font-size: 17px;
  font-weight: 600;
  color: #333;
}

.close-btn {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #f5f5f5;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.close-btn svg {
  width: 16px;
  height: 16px;
  color: #666;
}

.dialog-body {
  padding: 20px 20px 0px 20px;
  max-height: 60vh;
  /* overflow-y: auto; */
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

.upload-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 30px;
  border: 2px dashed #e8e8e8;
  border-radius: 12px;
  text-align: center;
  color: #999;
  cursor: pointer;
  transition: all 0.3s;
}

.upload-box:hover {
  border-color: #667eea;
  background: rgba(102, 126, 234, 0.05);
}

.upload-box svg {
  width: 36px;
  height: 36px;
  color: #667eea;
}

.image-upload-area {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 12px;
  margin-top: 12px;
}

.image-box {
  position: relative;
  aspect-ratio: 1;
  border-radius: 8px;
  overflow: hidden;
  cursor: pointer;
}

.preview-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.img-overlay {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: opacity 0.3s;
}

.image-box:hover .img-overlay {
  opacity: 1;
}

.zoom-icon {
  width: 24px;
  height: 24px;
  color: white;
}

.delete-btn {
  position: absolute;
  top: 4px;
  right: 4px;
  width: 20px;
  height: 20px;
  padding: 2px;
  background: rgba(0, 0, 0, 0.6);
  border-radius: 50%;
  color: white;
  cursor: pointer;
  opacity: 1;
  transition: opacity 0.3s;
}

.image-box:hover .delete-btn {
  opacity: 1;
}

.delete-btn:hover {
  background: #ff4d4f;
}

.preview-modal {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.9);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 9999;
  padding: 40px;
}

.preview-close {
  position: absolute;
  top: 20px;
  right: 20px;
  width: 44px;
  height: 44px;
  padding: 10px;
  background: rgba(255, 255, 255, 0.2);
  border: none;
  border-radius: 50%;
  color: white;
  cursor: pointer;
}

.preview-close:hover {
  background: rgba(255, 255, 255, 0.3);
}

.preview-close svg {
  width: 100%;
  height: 100%;
}

.preview-full-image {
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
}

.form-textarea {
  width: 100%;
  padding: 14px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  resize: none;
  background: #fafafa;
}

.form-textarea:focus {
  border-color: #667eea;
  outline: none;
  background: white;
}

.dialog-footer {
  display: flex;
  gap: 12px;
  padding: 20px;
  border-top: 1px solid #f0f0f0;
  position: fixed;
  width: 100%;
  bottom: 0px;
}

.cancel-btn, .confirm-btn {
  flex: 1;
  padding: 14px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  border: none;
  transition: all 0.3s;
}

.cancel-btn:disabled, .confirm-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.cancel-btn {
  background: #f5f5f5;
  color: #666;
}

.confirm-btn {
  background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(82, 196, 26, 0.3);
}

/* 指派弹窗样式 */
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
  cursor: pointer;
}

.form-select.active {
  border-color: #667eea;
  background: white;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.select-input {
  flex: 1;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
  color: #333;
  padding: 0;
  cursor: pointer;
}

.select-input::placeholder {
  color: #999;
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
}

/* 固定定位的下拉框 - 用于弹窗内 */
.fixed-dropdown {
  position: fixed;
  top: auto;
  left: 16px;
  right: 16px;
  /* bottom: 100px; */
  max-height: 200px;
  border-radius: 12px;
}

.dropdown-list {
  max-height: 240px;
  overflow-y: auto;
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

.dropdown-empty {
  padding: 20px;
  text-align: center;
  color: #999;
  font-size: 13px;
}

.confirm-btn:disabled {
  background: #ccc;
  box-shadow: none;
  cursor: not-allowed;
}
</style>