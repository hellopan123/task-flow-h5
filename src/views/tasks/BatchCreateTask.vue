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
      <span class="navbar-title">批量创建任务</span>
      <div class="placeholder"></div>
    </div>

    <div class="form-content">
      <!-- 步骤1: 选择关联需求 -->
      <div class="form-card">
        <div class="step-indicator">
          <div class="step-dot">1</div>
          <span class="step-title">选择关联需求</span>
        </div>
        <div class="select-wrapper" @click.stop>
          <div class="form-select" :class="{ active: requirementDropdownOpen }" @click="toggleDropdown">
            <input
              v-model="requirementSearch"
              type="text"
              class="select-input"
              :placeholder="form.requirement_id ? '' : '搜索或选择需求...'"
              @focus="requirementDropdownOpen = true"
              @input="requirementDropdownOpen = true"
            />
            <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M6 9l6 6 6-6"/>
            </svg>
          </div>
          <div class="dropdown-panel" v-if="requirementDropdownOpen">
            <div class="dropdown-list">
              <div
                v-for="opt in filteredOptions"
                :key="opt.value"
                class="dropdown-item"
                :class="{ selected: form.requirement_id === opt.value }"
                @click="selectOption(opt.value, opt.label)"
              >{{ opt.label }}</div>
              <div class="dropdown-empty" v-if="!filteredOptions.length">无匹配结果</div>
            </div>
          </div>
        </div>
      </div>

      <!-- 步骤2: 上传Excel -->
      <div class="form-card">
        <div class="step-indicator">
          <div class="step-dot">2</div>
          <span class="step-title">上传Excel文件</span>
        </div>
        <div class="upload-area" :class="{ uploaded: form.file }" @click="triggerUpload">
          <div class="upload-icon" v-if="!form.file">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/>
              <polyline points="17,8 12,3 7,8"/>
              <line x1="12" y1="3" x2="12" y2="15"/>
            </svg>
          </div>
          <div class="upload-success" v-else>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M22 11.08V12a10 10 0 11-5.93-9.14"/>
              <polyline points="22,4 12,14.01 9,11.01"/>
            </svg>
          </div>
          <span class="upload-text" v-if="!form.file">点击上传Excel文件</span>
          <span class="upload-filename" v-else>{{ form.file.name }}</span>
          <span class="upload-hint">支持 .xlsx, .xls 格式</span>
        </div>
        <input ref="fileInput" type="file" accept=".xlsx,.xls" @change="handleFileChange" hidden />
        <a class="download-template" @click="downloadTemplate">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4"/>
            <polyline points="7,10 12,15 17,10"/>
            <line x1="12" y1="15" x2="12" y2="3"/>
          </svg>
          下载导入模板
        </a>
      </div>

      <!-- 步骤3: 分组规则 -->
      <div class="form-card">
        <div class="step-indicator">
          <div class="step-dot">3</div>
          <span class="step-title">分组规则</span>
        </div>
        <div class="group-options">
          <label class="group-option" :class="{ active: form.groupType === 'count' }">
            <input type="radio" v-model="form.groupType" value="count" />
            <div class="option-content">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <rect x="3" y="3" width="7" height="7"/>
                <rect x="14" y="3" width="7" height="7"/>
                <rect x="14" y="14" width="7" height="7"/>
                <rect x="3" y="14" width="7" height="7"/>
              </svg>
              <span>按数量分组</span>
            </div>
          </label>
          <label class="group-option" :class="{ active: form.groupType === 'column' }">
            <input type="radio" v-model="form.groupType" value="column" />
            <div class="option-content">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <line x1="8" y1="6" x2="21" y2="6"/>
                <line x1="8" y1="12" x2="21" y2="12"/>
                <line x1="8" y1="18" x2="21" y2="18"/>
                <line x1="3" y1="6" x2="3.01" y2="6"/>
                <line x1="3" y1="12" x2="3.01" y2="12"/>
                <line x1="3" y1="18" x2="3.01" y2="18"/>
              </svg>
              <span>按列分组</span>
            </div>
          </label>
        </div>
        <div class="group-config" v-if="form.groupType === 'count'">
          <span class="config-label">每</span>
          <input
            v-model.number="form.groupCount"
            type="number"
            class="count-input"
            min="1"
            max="100"
          />
          <span class="config-label">条任务为一组</span>
        </div>
      </div>

      <!-- 预览 -->
      <div class="form-card preview-card" v-if="form.file">
        <div class="step-indicator">
          <div class="step-dot">4</div>
          <span class="step-title">预览</span>
        </div>
        <div class="preview-info">
          <div class="preview-stat">
            <span class="stat-value">{{ excelData.length || 20 }}</span>
            <span class="stat-label">总任务数</span>
          </div>
          <div class="preview-divider"></div>
          <div class="preview-stat">
            <span class="stat-value">{{ Math.ceil((excelData.length || 20) / (form.groupCount || 10)) }}</span>
            <span class="stat-label">将创建任务组</span>
          </div>
        </div>
      </div>

      <button class="submit-btn" @click="handleSubmit" :disabled="!canSubmit">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 2L2 7l10 5 10-5-10-5z"/>
          <path d="M2 17l10 5 10-5"/>
          <path d="M2 12l10 5 10-5"/>
        </svg>
        确认批量创建
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useTaskStore } from '@/stores/task'
import * as XLSX from 'xlsx'

const router = useRouter()
const taskStore = useTaskStore()
const fileInput = ref(null)

// 关联需求下拉
const requirementDropdownOpen = ref(false)
const requirementSearch = ref('')

const requirementOptions = [
  { value: '', label: '请选择需求' },
  { value: '1', label: '用户模块 - 登录注册功能' },
  { value: '2', label: '商品模块 - 商品展示功能' },
  { value: '3', label: '订单模块 - 订单处理功能' },
  { value: '4', label: '支付模块 - 支付功能' },
  { value: '5', label: '购物车模块 - 购物车功能' },
  { value: '6', label: '用户模块 - 个人中心' },
  { value: '7', label: '用户模块 - 收货地址' },
  { value: '8', label: '商品模块 - 商品搜索' },
  { value: '9', label: '商品模块 - 商品分类' },
  { value: '10', label: '订单模块 - 订单列表' },
  { value: '11', label: '订单模块 - 订单详情' },
  { value: '12', label: '后台模块 - 管理员登录' }
]

const filteredOptions = computed(() => {
  if (!requirementSearch.value) return requirementOptions
  const keyword = requirementSearch.value.toLowerCase()
  return requirementOptions.filter(opt => opt.label.toLowerCase().includes(keyword))
})

const toggleDropdown = () => {
  requirementDropdownOpen.value = !requirementDropdownOpen.value
}

const selectOption = (value, label) => {
  form.value.requirement_id = value
  requirementSearch.value = label
  requirementDropdownOpen.value = false
}

const form = ref({
  requirement_id: '',
  file: null,
  groupType: 'count',
  groupCount: 10
})

const excelData = ref([])

const canSubmit = computed(() => form.value.requirement_id && form.value.file)

const closeDropdowns = () => {
  requirementDropdownOpen.value = false
}

const triggerUpload = () => fileInput.value.click()

const handleFileChange = (e) => {
  const file = e.target.files[0]
  if (file) {
    form.value.file = file
    const reader = new FileReader()
    reader.onload = (e) => {
      const data = new Uint8Array(e.target.result)
      const workbook = XLSX.read(data, { type: 'array' })
      const firstSheet = workbook.Sheets[workbook.SheetNames[0]]
      const jsonData = XLSX.utils.sheet_to_json(firstSheet)
      excelData.value = jsonData
    }
    reader.readAsArrayBuffer(file)
  }
}

const downloadTemplate = () => {
  const template = [
    { 任务标题: '任务1', 任务描述: '描述1', 优先级: 2, 截止日期: '2024-03-01' },
    { 任务标题: '任务2', 任务描述: '描述2', 优先级: 3, 截止日期: '2024-03-02' }
  ]
  const ws = XLSX.utils.json_to_sheet(template)
  const wb = XLSX.utils.book_new()
  XLSX.utils.book_append_sheet(wb, ws, '任务模板')
  XLSX.writeFile(wb, '任务导入模板.xlsx')
}

const handleSubmit = () => {
  if (!canSubmit.value) return

  const tasks = Array.from({ length: excelData.value.length || 20 }, (_, i) => ({
    title: `批量任务${i + 1}`,
    description: '批量创建的任务',
    priority: 2,
    due_date: '2024-03-15',
    project_id: 1
  }))

  taskStore.batchCreateTasks(tasks, Number(form.value.requirement_id))
  alert('批量创建成功')
  router.back()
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
  height: 280px;
  pointer-events: none;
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
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  top: 100px;
  left: -50px;
}

.navbar {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 50px 16px 20px;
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
  margin-bottom: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.step-indicator {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}

.step-dot {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  font-weight: 600;
}

.step-title {
  font-size: 15px;
  font-weight: 600;
  color: #333;
}

.upload-area {
  border: 2px dashed #e0e0e0;
  border-radius: 16px;
  padding: 30px;
  text-align: center;
  margin-bottom: 16px;
  cursor: pointer;
  transition: all 0.3s;
}

.upload-area:hover {
  border-color: #667eea;
  background: rgba(102, 126, 234, 0.05);
}

.upload-area.uploaded {
  border-color: #52c41a;
  background: rgba(82, 196, 26, 0.05);
}

.upload-icon svg, .upload-success svg {
  width: 48px;
  height: 48px;
  margin-bottom: 12px;
}

.upload-icon {
  color: #667eea;
}

.upload-success {
  color: #52c41a;
}

.upload-text {
  display: block;
  font-size: 15px;
  color: #666;
  margin-bottom: 6px;
}

.upload-filename {
  display: block;
  font-size: 15px;
  font-weight: 500;
  color: #333;
  margin-bottom: 6px;
  word-break: break-all;
}

.upload-hint {
  font-size: 12px;
  color: #999;
}

.download-template {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  color: #667eea;
  font-size: 14px;
  font-weight: 500;
}

.download-template svg {
  width: 18px;
  height: 18px;
}

.group-options {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
  margin-bottom: 16px;
}

.group-option {
  position: relative;
  cursor: pointer;
}

.group-option input {
  display: none;
}

.option-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 16px;
  background: #f5f5f5;
  border-radius: 12px;
  border: 2px solid transparent;
  transition: all 0.3s;
}

.group-option.active .option-content {
  background: white;
  border-color: #667eea;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.2);
}

.option-content svg {
  width: 28px;
  height: 28px;
  color: #999;
}

.group-option.active .option-content svg {
  color: #667eea;
}

.option-content span {
  font-size: 14px;
  font-weight: 500;
  color: #666;
}

.group-option.active .option-content span {
  color: #333;
}

.group-config {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

.config-label {
  font-size: 14px;
  color: #666;
}

.count-input {
  width: 70px;
  padding: 10px;
  border: 1px solid #e8e8e8;
  border-radius: 10px;
  text-align: center;
  font-size: 15px;
  font-weight: 600;
}

.count-input:focus {
  border-color: #667eea;
  outline: none;
}

.preview-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.preview-card .step-title {
  color: white;
}

.preview-card .step-dot {
  background: white;
  color: #667eea;
}

.preview-info {
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 12px;
  padding: 20px;
}

.preview-stat {
  text-align: center;
  flex: 1;
}

.stat-value {
  display: block;
  font-size: 32px;
  font-weight: 700;
  color: white;
}

.stat-label {
  font-size: 13px;
  color: rgba(255, 255, 255, 0.8);
}

.preview-divider {
  width: 1px;
  height: 50px;
  background: rgba(255, 255, 255, 0.3);
  margin: 0 20px;
}

.submit-btn {
  width: 100%;
  padding: 16px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border-radius: 14px;
  font-size: 16px;
  font-weight: 600;
  margin-top: 8px;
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

.submit-btn:disabled {
  background: #ccc;
  box-shadow: none;
}

.submit-btn svg {
  width: 20px;
  height: 20px;
}

/* 下拉框样式 */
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
</style>