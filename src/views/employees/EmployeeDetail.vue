<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="navbar">
      <button class="back-btn" @click="isEditing ? cancelEdit() : $router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">{{ isEditing ? '编辑员工' : '员工详情' }}</span>
      <button class="edit-btn" @click="isEditing ? handleEdit() : openEditDialog()">
        {{ isEditing ? '保存' : '编辑' }}
      </button>
    </div>

    <!-- 编辑模式 -->
    <div class="edit-card" v-if="isEditing">
      <div class="form-item">
        <label>姓名 <span class="required">*</span></label>
        <input v-model="editForm.nickname" placeholder="请输入姓名" class="form-input" />
      </div>
      <div class="form-item">
        <label>手机号 <span class="required">*</span></label>
        <input v-model="editForm.phone" placeholder="请输入手机号" class="form-input" />
      </div>
      <div class="form-item">
        <label>邮箱</label>
        <input v-model="editForm.email" placeholder="请输入邮箱" class="form-input" />
      </div>
      <div class="form-item">
        <label>职位</label>
        <input v-model="editForm.position" placeholder="请输入职位" class="form-input" />
      </div>
      <div class="edit-actions">
        <button class="cancel-btn" @click="cancelEdit">取消</button>
        <button class="save-btn" @click="handleEdit">保存</button>
      </div>
    </div>

    <!-- 查看模式 -->
    <template v-else>
      <div class="profile-header" v-if="employee">
        <div class="avatar" :style="{ background: getAvatarGradient(employee.id) }">
          {{ employee.nickname.charAt(0) }}
        </div>
        <div class="name">{{ employee.nickname }}</div>
        <div class="position">{{ employee.position || '未设置职位' }}</div>
        <div class="status-badge" :class="{ disabled: employee.status === 2 }">
          {{ employee.status === 1 ? '在职' : '禁用' }}
        </div>
      </div>

      <div class="info-card" v-if="employee">
        <div class="card-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <circle cx="12" cy="12" r="10"/>
            <line x1="12" y1="16" x2="12" y2="12"/>
            <line x1="12" y1="8" x2="12.01" y2="8"/>
          </svg>
          <span>基本信息</span>
        </div>
        <div class="info-list">
          <div class="info-row">
            <span class="label">手机号码</span>
            <span class="value">{{ employee.phone }}</span>
          </div>
          <div class="info-row">
            <span class="label">邮箱地址</span>
            <span class="value">{{ employee.email || '未设置' }}</span>
          </div>
          <div class="info-row">
            <span class="label">所属部门</span>
            <span class="value">技术部</span>
          </div>
          <div class="info-row">
            <span class="label">入职时间</span>
            <span class="value">{{ employee.create_time?.split(' ')[0] }}</span>
          </div>
        </div>
      </div>

      <div class="stats-card" v-if="employee">
        <div class="card-header">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M18 20V10"/>
            <path d="M12 20V4"/>
            <path d="M6 20v-6"/>
          </svg>
          <span>任务统计</span>
        </div>
        <div class="stats-grid">
          <div class="stat-item">
            <div class="stat-ring pending">
              <span class="stat-num">{{ taskStats?.pending || 0 }}</span>
            </div>
            <span class="stat-label">待处理</span>
          </div>
          <div class="stat-item">
            <div class="stat-ring progress">
              <span class="stat-num">{{ taskStats?.in_progress || 0 }}</span>
            </div>
            <span class="stat-label">进行中</span>
          </div>
          <div class="stat-item">
            <div class="stat-ring completed">
              <span class="stat-num">{{ taskStats?.completed || 0 }}</span>
            </div>
            <span class="stat-label">已完成</span>
          </div>
          <div class="stat-item">
            <div class="stat-ring closed">
              <span class="stat-num">{{ taskStats?.closed || 0 }}</span>
            </div>
            <span class="stat-label">已关闭</span>
          </div>
        </div>
      </div>
    </template>

    <TabBar />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useEmployeeStore } from '@/stores/employee'
import { useTaskStore } from '@/stores/task'
import TabBar from '@/components/TabBar.vue'

const route = useRoute()
const employeeStore = useEmployeeStore()
const taskStore = useTaskStore();

const employee = ref(null)
const taskStats = ref(null)
const isEditing = ref(false)
const editForm = ref({ nickname: '', phone: '', email: '', position: '' })

const gradients = [
  'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
  'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)',
  'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)',
  'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)',
  'linear-gradient(135deg, #fa709a 0%, #fee140 100%)',
  'linear-gradient(135deg, #a8edea 0%, #fed6e3 100%)'
]

const getAvatarGradient = (id) => gradients[id % gradients.length]

const openEditDialog = () => {
  if (employee.value) {
    editForm.value = {
      nickname: employee.value.nickname || '',
      phone: employee.value.phone || '',
      email: employee.value.email || '',
      position: employee.value.position || ''
    }
    isEditing.value = true
  }
}

const cancelEdit = () => {
  isEditing.value = false
}

const handleEdit = async () => {
  if (!editForm.value.nickname || !editForm.value.phone) {
    alert('请填写必填信息')
    return
  }
  try {
    await employeeStore.updateEmployee(route.params.id, editForm.value)
    employee.value = await employeeStore.getEmployeeById(route.params.id)
    isEditing.value = false
  } catch (error) {
    alert('更新失败')
  }
}

onMounted(async () => {
  employee.value = await employeeStore.getEmployeeById(route.params.id);
  taskStats.value = await taskStore.getStatsByOwnerId(route.params.id);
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
  height: 340px;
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
  width: 180px;
  height: 180px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  top: 150px;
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

.edit-btn {
  color: white;
  font-size: 14px;
  font-weight: 500;
  background: rgba(255, 255, 255, 0.2);
  padding: 8px 16px;
  border-radius: 20px;
}

.profile-header {
  position: relative;
  z-index: 10;
  background: white;
  margin: 16px;
  border-radius: 20px;
  padding: 30px 20px;
  text-align: center;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.avatar {
  width: 80px;
  height: 80px;
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 32px;
  font-weight: 600;
  margin: 0 auto 16px;
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
}

.name {
  font-size: 22px;
  font-weight: 700;
  color: #333;
  margin-bottom: 6px;
}

.position {
  font-size: 14px;
  color: #666;
  margin-bottom: 12px;
}

.status-badge {
  display: inline-block;
  padding: 6px 16px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 500;
  background: #f6ffed;
  color: #52c41a;
}

.status-badge.disabled {
  background: #fff1f0;
  color: #f5222d;
}

.info-card, .stats-card {
  position: relative;
  z-index: 10;
  background: white;
  margin: 0 16px 16px;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
  overflow: hidden;
}

.card-header {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 16px 20px;
  border-bottom: 1px solid #f0f0f0;
  font-size: 15px;
  font-weight: 600;
  color: #333;
}

.card-header svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.info-list {
  padding: 4px 0;
}

.info-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 14px 20px;
}

.info-row:not(:last-child) {
  border-bottom: 1px solid #f5f5f5;
}

.label {
  font-size: 14px;
  color: #999;
}

.value {
  font-size: 14px;
  color: #333;
  font-weight: 500;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  padding: 20px;
}

.stat-item {
  text-align: center;
}

.stat-ring {
  width: 56px;
  height: 56px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 8px;
}

.stat-ring.pending {
  background: linear-gradient(135deg, #fffbe6 0%, #fff1f0 100%);
}

.stat-ring.progress {
  background: linear-gradient(135deg, #e6f7ff 0%, #d6e4ff 100%);
}

.stat-ring.completed {
  background: linear-gradient(135deg, #f6ffed 0%, #d9f7be 100%);
}

.stat-ring.closed {
  background: linear-gradient(135deg, #f5f5f5 0%, #e8e8e8 100%);
}

.stat-num {
  font-size: 20px;
  font-weight: 700;
  color: #333;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

/* 编辑模式 */
.edit-card {
  position: relative;
  z-index: 10;
  background: white;
  margin: 16px;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.edit-card .form-item {
  margin-bottom: 16px;
}

.edit-card .form-item label {
  display: block;
  margin-bottom: 8px;
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.edit-card .required {
  color: #f5222d;
}

.edit-card .form-input {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  box-sizing: border-box;
}

.edit-card .form-input:focus {
  border-color: #667eea;
  outline: none;
  background: white;
}

.edit-actions {
  display: flex;
  gap: 12px;
  margin-top: 24px;
}

.edit-actions .cancel-btn {
  flex: 1;
  padding: 14px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 500;
  background: #f5f5f5;
  color: #666;
  border: none;
  cursor: pointer;
}

.edit-actions .save-btn {
  flex: 1;
  padding: 14px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 500;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  cursor: pointer;
}
</style>