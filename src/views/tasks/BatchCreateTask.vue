<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">批量创建任务</span>
    </div>

    <div class="form-content">
      <!-- 步骤1: 选择关联需求 -->
      <div class="form-section">
        <div class="section-title">步骤1: 选择关联需求</div>
        <select v-model="form.requirement_id">
          <option value="">选择需求</option>
          <option value="1">用户模块</option>
          <option value="2">商品模块</option>
          <option value="3">订单模块</option>
        </select>
      </div>

      <!-- 步骤2: 上传Excel -->
      <div class="form-section">
        <div class="section-title">步骤2: 上传Excel文件</div>
        <div class="upload-area" @click="triggerUpload">
          <span v-if="!form.file">📁 点击上传文件</span>
          <span v-else>✅ {{ form.file.name }}</span>
        </div>
        <input ref="fileInput" type="file" accept=".xlsx,.xls" @change="handleFileChange" hidden />
        <a class="download-template" @click="downloadTemplate">📥 下载模板</a>
      </div>

      <!-- 步骤3: 分组规则 -->
      <div class="form-section">
        <div class="section-title">步骤3: 分组规则</div>
        <div class="radio-group">
          <label>
            <input type="radio" v-model="form.groupType" value="count" />
            每N条为一组
          </label>
          <input v-if="form.groupType === 'count'" v-model="form.groupCount" type="number" placeholder="10条/组" class="count-input" />
        </div>
        <div class="radio-group">
          <label>
            <input type="radio" v-model="form.groupType" value="column" />
            按指定列分组
          </label>
        </div>
      </div>

      <!-- 预览 -->
      <div class="preview-section" v-if="form.file">
        <div class="section-title">预览</div>
        <div class="preview-info">
          <span>共 20 条，将创建 {{ Math.ceil(20 / (form.groupCount || 10)) }} 个任务</span>
        </div>
      </div>

      <button class="submit-btn" @click="handleSubmit" :disabled="!canSubmit">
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

const form = ref({
  requirement_id: '',
  file: null,
  groupType: 'count',
  groupCount: 10
})

const canSubmit = computed(() => form.value.requirement_id && form.value.file)

const triggerUpload = () => fileInput.value.click()

const handleFileChange = (e) => {
  const file = e.target.files[0]
  if (file) {
    form.value.file = file
    // 解析Excel
    const reader = new FileReader()
    reader.onload = (e) => {
      const data = new Uint8Array(e.target.result)
      const workbook = XLSX.read(data, { type: 'array' })
      const firstSheet = workbook.Sheets[workbook.SheetNames[0]]
      const jsonData = XLSX.utils.sheet_to_json(firstSheet)
      console.log('Excel data:', jsonData)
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

  const tasks = Array.from({ length: 20 }, (_, i) => ({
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
  background: #f5f5f5;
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

.form-content {
  padding: 16px;
}

.form-section, .preview-section {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
}

.section-title {
  font-size: 15px;
  font-weight: 600;
  margin-bottom: 12px;
}

.form-section select, .form-section input {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  margin-bottom: 12px;
}

.upload-area {
  padding: 30px;
  border: 2px dashed #ddd;
  border-radius: 8px;
  text-align: center;
  color: #666;
  margin-bottom: 12px;
  cursor: pointer;
}

.download-template {
  color: #1890ff;
  font-size: 14px;
}

.radio-group {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-bottom: 12px;
}

.radio-group label {
  display: flex;
  align-items: center;
  gap: 8px;
}

.count-input {
  width: 100px;
  padding: 8px;
  border: 1px solid #ddd;
  border-radius: 6px;
}

.preview-info {
  padding: 12px;
  background: #f5f5f5;
  border-radius: 8px;
  text-align: center;
  color: #666;
}

.submit-btn {
  width: 100%;
  padding: 14px;
  background: #1890ff;
  color: white;
  border-radius: 8px;
  font-size: 16px;
}

.submit-btn:disabled {
  background: #ccc;
}
</style>