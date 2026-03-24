<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">任务详情</span>
      <span class="more-btn">⋮</span>
    </div>

    <div class="detail-content" v-if="task">
      <!-- 任务标题 -->
      <div class="task-title-section">
        <span class="priority-tag" :class="`priority-${task.priority}`">
          {{ getPriorityText(task.priority) }}
        </span>
        <h2>{{ task.title }}</h2>
      </div>

      <!-- 状态信息 -->
      <div class="info-card">
        <div class="info-row">
          <span class="info-label">状态</span>
          <select v-model="task.status" class="status-select" :class="`status-${task.status}`">
            <option value="1">待处理</option>
            <option value="2">进行中</option>
            <option value="3">已完成</option>
            <option value="4">已关闭</option>
          </select>
        </div>
        <div class="info-row">
          <span class="info-label">负责人</span>
          <span>{{ task.owner_name || '未指派' }}</span>
        </div>
        <div class="info-row">
          <span class="info-label">创建人</span>
          <span>张三</span>
        </div>
        <div class="info-row">
          <span class="info-label">截止日期</span>
          <span>{{ task.due_date || '-' }}</span>
        </div>
        <div class="info-row">
          <span class="info-label">创建时间</span>
          <span>{{ task.create_time }}</span>
        </div>
      </div>

      <!-- 任务描述 -->
      <div class="section">
        <div class="section-title">任务描述</div>
        <div class="description">{{ task.description || '暂无描述' }}</div>
      </div>

      <!-- 附件 -->
      <div class="section">
        <div class="section-header">
          <span class="section-title">📎 附件 (0)</span>
          <span class="add-btn">上传</span>
        </div>
      </div>

      <!-- 评论 -->
      <div class="section">
        <div class="section-header">
          <span class="section-title">💬 评论 (0)</span>
        </div>
        <div class="comment-input">
          <input type="text" placeholder="添加评论..." />
        </div>
      </div>

      <!-- 操作按钮 -->
      <div class="action-buttons">
        <button class="btn" @click="showAssignDialog = true">指派</button>
        <button class="btn primary" @click="handleStart" v-if="task.status === 1">开始</button>
        <button class="btn success" @click="showCompleteDialog = true" v-if="task.status === 2">完成</button>
        <button class="btn" @click="handleClose" v-if="task.status === 3">审核关闭</button>
      </div>
    </div>

    <!-- 完成任务弹窗 -->
    <div class="dialog-overlay" v-if="showCompleteDialog" @click="showCompleteDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>完成任务</span>
          <button @click="showCompleteDialog = false">×</button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>任务完整截图 *</label>
            <div class="upload-box">📷 点击上传截图</div>
          </div>
          <div class="form-item">
            <label>资料文件</label>
            <div class="upload-box">📁 点击上传文件</div>
          </div>
          <div class="form-item">
            <label>备注信息</label>
            <textarea rows="3" placeholder="请输入备注"></textarea>
          </div>
        </div>
        <div class="dialog-footer">
          <button @click="showCompleteDialog = false">取消</button>
          <button class="primary" @click="handleComplete">确认完成</button>
        </div>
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
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useTaskStore } from '@/stores/task'

const route = useRoute()
const taskStore = useTaskStore()

const task = ref(null)
const showAssignDialog = ref(false)
const showCompleteDialog = ref(false)

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const handleStart = () => {
  task.value.status = 2
  taskStore.updateTaskStatus(task.value.id, 2)
}

const handleComplete = () => {
  task.value.status = 3
  taskStore.updateTaskStatus(task.value.id, 3)
  showCompleteDialog.value = false
}

const handleClose = () => {
  task.value.status = 4
  taskStore.updateTaskStatus(task.value.id, 4)
}

onMounted(() => {
  task.value = taskStore.getTaskById(route.params.id)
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
}

.back-btn, .more-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }

.detail-content { padding: 16px; }

.task-title-section {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
}

.task-title-section h2 {
  font-size: 18px;
  margin-top: 10px;
}

.priority-tag {
  font-size: 12px;
  padding: 4px 10px;
  border-radius: 4px;
}

.priority-1 { background: #f0f0f0; color: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }

.info-card {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
}

.info-row {
  display: flex;
  justify-content: space-between;
  padding: 10px 0;
  border-bottom: 1px solid #f0f0f0;
}

.info-row:last-child { border: none; }
.info-label { color: #999; }

.status-select {
  padding: 4px 8px;
  border-radius: 4px;
  border: none;
  font-size: 13px;
}

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.section {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
}

.section-header {
  display: flex;
  justify-content: space-between;
}

.section-title { font-size: 15px; font-weight: 600; }
.add-btn { color: #1890ff; }

.description { color: #666; margin-top: 8px; line-height: 1.6; }

.comment-input input {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 8px;
  margin-top: 10px;
}

.action-buttons {
  display: flex;
  gap: 10px;
  padding: 16px;
  position: fixed;
  bottom: 70px;
  left: 0;
  right: 0;
  background: white;
}

.btn {
  flex: 1;
  padding: 12px;
  border-radius: 8px;
  background: #f5f5f5;
  color: #333;
  font-size: 14px;
}

.btn.primary { background: #1890ff; color: white; }
.btn.success { background: #52c41a; color: white; }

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
}

.dialog-header {
  display: flex;
  justify-content: space-between;
  padding: 16px;
  border-bottom: 1px solid #eee;
  font-size: 17px;
  font-weight: 600;
}

.dialog-body { padding: 16px; }

.form-item { margin-bottom: 16px; }
.form-item label { display: block; margin-bottom: 8px; font-size: 14px; }
.form-item input, .form-item textarea {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 8px;
}

.upload-box {
  padding: 30px;
  border: 2px dashed #ddd;
  border-radius: 8px;
  text-align: center;
  color: #999;
}

.dialog-footer {
  display: flex;
  gap: 12px;
  padding: 16px;
  border-top: 1px solid #eee;
}

.dialog-footer button {
  flex: 1;
  padding: 12px;
  border-radius: 8px;
  background: #f5f5f5;
}

.dialog-footer button.primary {
  background: #52c41a;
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