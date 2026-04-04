<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">员工管理</span>
      <button class="add-btn" @click="showAddDialog = true">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 5v14M5 12h14"/>
        </svg>
        添加
      </button>
    </div>

    <!-- 搜索栏 -->
    <div class="search-container">
      <div class="search-box" :class="{ focus: searchFocus }">
        <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="11" cy="11" r="8"/>
          <path d="M21 21l-4.35-4.35"/>
        </svg>
        <input
          v-model="searchKeyword"
          type="text"
          placeholder="搜索员工..."
          @input="handleSearch"
          @focus="searchFocus = true"
          @blur="searchFocus = false"
        />
      </div>
    </div>

    <!-- 员工统计 -->
    <div class="stats-bar">
      <div class="stat-item">
        <span class="stat-value">{{ employees.length }}</span>
        <span class="stat-label">在职员工</span>
      </div>
      <div class="stat-divider"></div>
      <div class="stat-item">
        <span class="stat-value">{{ activeCount }}</span>
        <span class="stat-label">活跃成员</span>
      </div>
    </div>

    <!-- 员工列表 -->
    <div class="employee-list">
      <div
        v-for="emp in employees"
        :key="emp.id"
        class="employee-card"
        @click="$router.push(`/employees/${emp.id}`)"
      >
        <div class="emp-avatar" :style="{ background: getAvatarGradient(emp.id) }">
          {{ emp.nickname.charAt(0) }}
        </div>
        <div class="emp-info">
          <div class="emp-name-row">
            <span class="emp-name">{{ emp.nickname }}</span>
            <span class="emp-status" :class="{ disabled: emp.status === 2 }">
              {{ emp.status === 1 ? '在职' : '禁用' }}
            </span>
          </div>
          <div class="emp-position">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="2" y="7" width="20" height="14" rx="2" ry="2"/>
              <path d="M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16"/>
            </svg>
            {{ emp.position || '未设置职位' }}
          </div>
          <div class="emp-contact">
            <span>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/>
              </svg>
              {{ emp.phone }}
            </span>
          </div>
        </div>
        <div class="emp-arrow">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M9 18l6-6-6-6"/>
          </svg>
        </div>
      </div>

      <!-- 空状态 -->
      <div class="empty-state" v-if="employees.length === 0">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
          <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/>
          <circle cx="9" cy="7" r="4"/>
          <path d="M23 21v-2a4 4 0 00-3-3.87"/>
          <path d="M16 3.13a4 4 0 010 7.75"/>
        </svg>
        <p>暂无员工</p>
      </div>
    </div>

    <!-- 添加员工弹窗 -->
    <div class="dialog-overlay" v-if="showAddDialog" @click="showAddDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>添加员工</span>
          <button class="close-btn" @click="showAddDialog = false">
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
              姓名 <span class="required">*</span>
            </label>
            <input v-model="newEmployee.nickname" placeholder="请输入姓名" class="form-input" />
          </div>
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/>
              </svg>
              手机号 <span class="required">*</span>
            </label>
            <input v-model="newEmployee.phone" placeholder="请输入手机号" class="form-input" />
          </div>
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/>
                <polyline points="22,6 12,13 2,6"/>
              </svg>
              邮箱
            </label>
            <input v-model="newEmployee.email" placeholder="请输入邮箱" class="form-input" />
          </div>
          <div class="form-item">
            <label>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <rect x="2" y="7" width="20" height="14" rx="2" ry="2"/>
                <path d="M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16"/>
              </svg>
              职位
            </label>
            <input v-model="newEmployee.position" placeholder="请输入职位" class="form-input" />
          </div>
        </div>
        <div class="dialog-footer">
          <button class="cancel-btn" @click="showAddDialog = false">取消</button>
          <button class="confirm-btn" @click="handleAddEmployee">添加员工</button>
        </div>
      </div>
    </div>

    <TabBar />
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useEmployeeStore } from '@/stores/employee'
import TabBar from '@/components/TabBar.vue'
import {showSuccessToast,showToast} from 'vant'

const employeeStore = useEmployeeStore()

const searchKeyword = ref('')
const searchFocus = ref(false)
const showAddDialog = ref(false)
const newEmployee = ref({ nickname: '', phone: '', email: '', position: '' })

const employees = ref([])

const activeCount = computed(() => employees.value.filter(e => e.status === 1).length)

const gradients = [
  'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
  'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)',
  'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)',
  'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)',
  'linear-gradient(135deg, #fa709a 0%, #fee140 100%)',
  'linear-gradient(135deg, #a8edea 0%, #fed6e3 100%)'
]

const getAvatarGradient = (id) => gradients[id % gradients.length]

// 防抖函数
const debounce = (fn, delay = 300) => {
  let timer = null
  return (...args) => {
    if (timer) clearTimeout(timer)
    timer = setTimeout(() => fn(...args), delay)
  }
}

const handleSearch = debounce(async () => {
  if (searchKeyword.value) {
    employees.value = await employeeStore.searchEmployees(searchKeyword.value)
  } else {
    employees.value = await employeeStore.fetchEmployees()
  }
},500);

// 添加员工
const handleAddEmployee = async () => {
  if (!newEmployee.value.nickname) {
    showToast('请填写用户名')
    return
  }
  if (!newEmployee.value.phone) {
    showToast('请填写手机号')
    return
  }
  try {
    await employeeStore.createEmployee(newEmployee.value)
    showAddDialog.value = false
    showSuccessToast('添加成功');
    employees.value = await employeeStore.fetchEmployees()
    newEmployee.value = { nickname: '', phone: '', email: '', position: '' }
  } catch (error) {
    
  }
}

onMounted(async () => {
  employees.value = await employeeStore.fetchEmployees()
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
  height: 260px;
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

.add-btn {
  display: flex;
  align-items: center;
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

.search-container {
  position: relative;
  z-index: 10;
  padding: 16px;
}

.search-box {
  display: flex;
  align-items: center;
  background: white;
  border-radius: 14px;
  padding: 0 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
  transition: all 0.3s;
}

.search-box.focus {
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.2);
}

.search-icon {
  width: 20px;
  height: 20px;
  color: #999;
}

.search-box input {
  flex: 1;
  padding: 14px 12px;
  border: none;
  background: transparent;
  font-size: 14px;
  outline: none;
}

.stats-bar {
  position: relative;
  z-index: 10;
  display: flex;
  align-items: center;
  background: white;
  margin: 0 16px 16px;
  padding: 20px;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.stat-item {
  flex: 1;
  text-align: center;
}

.stat-value {
  display: block;
  font-size: 28px;
  font-weight: 700;
  color: #667eea;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

.stat-divider {
  width: 1px;
  height: 40px;
  background: #f0f0f0;
}

.employee-list {
  position: relative;
  z-index: 10;
  padding: 0 16px;
}

.employee-card {
  background: white;
  border-radius: 16px;
  padding: 16px;
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 14px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
  transition: all 0.3s;
}

.employee-card:active {
  transform: scale(0.98);
}

.emp-avatar {
  width: 52px;
  height: 52px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 20px;
  font-weight: 600;
  flex-shrink: 0;
}

.emp-info {
  flex: 1;
  min-width: 0;
}

.emp-name-row {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 6px;
}

.emp-name {
  font-size: 16px;
  font-weight: 600;
  color: #333;
}

.emp-status {
  font-size: 11px;
  padding: 3px 10px;
  border-radius: 20px;
  background: #f6ffed;
  color: #52c41a;
}

.emp-status.disabled {
  background: #fff1f0;
  color: #f5222d;
}

.emp-position {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #666;
  margin-bottom: 4px;
}

.emp-position svg {
  width: 14px;
  height: 14px;
  color: #999;
}

.emp-contact {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #666;
  margin-bottom: 4px;
}

.emp-contact span {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.emp-contact svg {
  width: 12px;
  height: 12px;
}

.emp-arrow {
  width: 24px;
  height: 24px;
  color: #ccc;
}

.emp-arrow svg {
  width: 20px;
  height: 20px;
}

.empty-state {
  text-align: center;
  padding: 60px 0;
  color: #999;
}

.empty-state svg {
  width: 60px;
  height: 60px;
  margin-bottom: 16px;
  opacity: 0.3;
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
  padding: 20px;
}

.form-item {
  margin-bottom: 20px;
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
  padding: 14px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  transition: all 0.3s;
}

.form-input:focus {
  border-color: #667eea;
  outline: none;
  background: white;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.dialog-footer {
  display: flex;
  gap: 12px;
  padding: 20px;
  border-top: 1px solid #f0f0f0;
}

.cancel-btn, .confirm-btn {
  flex: 1;
  padding: 14px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  border: none;
}

.cancel-btn {
  background: #f5f5f5;
  color: #666;
}

.confirm-btn {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}
</style>