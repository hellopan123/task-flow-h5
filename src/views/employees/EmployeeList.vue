<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">←</button>
      <span class="navbar-title">员工管理</span>
      <span class="add-btn" @click="showAddDialog = true">+ 添加</span>
    </div>

    <div class="search-bar">
      <input v-model="searchKeyword" type="text" placeholder="搜索员工..." @input="handleSearch" />
    </div>

    <div class="employee-list">
      <div
        v-for="emp in employees"
        :key="emp.id"
        class="employee-card"
        @click="$router.push(`/employees/${emp.id}`)"
      >
        <div class="emp-avatar">👤</div>
        <div class="emp-info">
          <div class="emp-name">{{ emp.nickname }}</div>
          <div class="emp-position">{{ emp.position }}</div>
          <div class="emp-contact">{{ emp.phone }} | {{ emp.email }}</div>
        </div>
        <div class="emp-status" :class="{ disabled: emp.status === 2 }">
          {{ emp.status === 1 ? '启用' : '禁用' }}
        </div>
      </div>
    </div>

    <!-- 添加员工弹窗 -->
    <div class="dialog-overlay" v-if="showAddDialog" @click="showAddDialog = false">
      <div class="dialog-content" @click.stop>
        <div class="dialog-header">
          <span>添加员工</span>
          <button @click="showAddDialog = false">×</button>
        </div>
        <div class="dialog-body">
          <div class="form-item">
            <label>姓名 *</label>
            <input v-model="newEmployee.nickname" placeholder="请输入姓名" />
          </div>
          <div class="form-item">
            <label>手机号 *</label>
            <input v-model="newEmployee.phone" placeholder="请输入手机号" />
          </div>
          <div class="form-item">
            <label>邮箱</label>
            <input v-model="newEmployee.email" placeholder="请输入邮箱" />
          </div>
          <div class="form-item">
            <label>职位</label>
            <input v-model="newEmployee.position" placeholder="请输入职位" />
          </div>
        </div>
        <div class="dialog-footer">
          <button @click="showAddDialog = false">取消</button>
          <button class="primary" @click="handleAddEmployee">添加</button>
        </div>
      </div>
    </div>

    <div class="tabbar">
      <div class="tab-item" @click="$router.push('/home')">
        <span class="tab-icon">🏠</span>
        <span class="tab-label">首页</span>
      </div>
      <div class="tab-item" @click="$router.push('/projects')">
        <span class="tab-icon">📁</span>
        <span class="tab-label">项目</span>
      </div>
      <div class="tab-item" @click="$router.push('/tasks')">
        <span class="tab-icon">✓</span>
        <span class="tab-label">任务</span>
      </div>
      <div class="tab-item active">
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
import { useEmployeeStore } from '@/stores/employee'

const employeeStore = useEmployeeStore()

const searchKeyword = ref('')
const showAddDialog = ref(false)
const newEmployee = ref({ nickname: '', phone: '', email: '', position: '' })

const employees = ref([])

const handleSearch = () => {
  employees.value = employeeStore.fetchEmployees(searchKeyword.value)
}

const handleAddEmployee = () => {
  if (!newEmployee.value.nickname || !newEmployee.value.phone) {
    alert('请填写必填信息')
    return
  }
  employeeStore.createEmployee(newEmployee.value)
  showAddDialog.value = false
  employees.value = employeeStore.fetchEmployees()
  newEmployee.value = { nickname: '', phone: '', email: '', position: '' }
}

onMounted(() => {
  employees.value = employeeStore.fetchEmployees()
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

.back-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }
.add-btn { color: #1890ff; }

.search-bar { padding: 12px 16px; background: white; }

.search-bar input {
  width: 100%;
  padding: 10px 16px;
  border-radius: 20px;
  background: #f5f5f5;
}

.employee-list { padding: 12px 16px; }

.employee-card {
  background: white;
  border-radius: 12px;
  padding: 14px;
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  gap: 12px;
}

.emp-avatar { font-size: 36px; }
.emp-info { flex: 1; }
.emp-name { font-size: 16px; font-weight: 600; margin-bottom: 4px; }
.emp-position { font-size: 13px; color: #666; margin-bottom: 2px; }
.emp-contact { font-size: 12px; color: #999; }

.emp-status {
  font-size: 12px;
  padding: 4px 10px;
  border-radius: 4px;
  background: #f6ffed;
  color: #52c41a;
}

.emp-status.disabled {
  background: #fff1f0;
  color: #f5222d;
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
.form-item input { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 8px; }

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
  background: #1890ff;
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