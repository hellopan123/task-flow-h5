<template>
  <div class="page-container">
    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">创建任务</span>
    </div>

    <div class="form-content">
      <div class="form-item">
        <label>任务标题 *</label>
        <input v-model="taskForm.title" type="text" placeholder="请输入任务标题" />
      </div>

      <div class="form-item">
        <label>关联需求 *</label>
        <select v-model="taskForm.requirement_id">
          <option value="">选择需求</option>
          <option value="1">用户模块</option>
          <option value="2">商品模块</option>
          <option value="3">订单模块</option>
        </select>
      </div>

      <div class="form-item">
        <label>负责人</label>
        <select v-model="taskForm.owner_id">
          <option value="">选择负责人</option>
          <option value="2">李四</option>
          <option value="3">王五</option>
          <option value="4">赵六</option>
        </select>
      </div>

      <div class="form-item">
        <label>优先级</label>
        <div class="radio-group">
          <label v-for="p in priorities" :key="p.value">
            <input type="radio" v-model="taskForm.priority" :value="p.value" />
            <span>{{ p.label }}</span>
          </label>
        </div>
      </div>

      <div class="form-item">
        <label>截止日期</label>
        <input v-model="taskForm.due_date" type="date" />
      </div>

      <div class="form-item">
        <label>任务描述</label>
        <textarea v-model="taskForm.description" placeholder="请输入任务描述" rows="4"></textarea>
      </div>

      <button class="submit-btn" @click="handleSubmit">提交任务</button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useTaskStore } from '@/stores/task'

const router = useRouter()
const taskStore = useTaskStore()

const priorities = [
  { value: 1, label: '低' },
  { value: 2, label: '中' },
  { value: 3, label: '高' },
  { value: 4, label: '紧急' }
]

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

const handleSubmit = () => {
  if (!taskForm.value.title) {
    alert('请输入任务标题')
    return
  }

  taskStore.createTask(taskForm.value)
  alert('创建成功')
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
.form-item select,
.form-item textarea {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  background: white;
}

.radio-group {
  display: flex;
  gap: 16px;
}

.radio-group label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
}

.submit-btn {
  width: 100%;
  padding: 14px;
  background: #1890ff;
  color: white;
  border-radius: 8px;
  font-size: 16px;
  margin-top: 20px;
}
</style>