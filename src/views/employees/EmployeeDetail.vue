<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">员工详情</span>
      <span class="edit-btn" @click="showEditDialog = true">编辑</span>
    </div>

    <div class="profile-header" v-if="employee">
      <div class="avatar">👤</div>
      <div class="name">{{ employee.nickname }}</div>
      <div class="position">{{ employee.position }}</div>
    </div>

    <div class="info-section" v-if="employee">
      <div class="info-row">
        <span class="label">📱 手机</span>
        <span>{{ employee.phone }}</span>
      </div>
      <div class="info-row">
        <span class="label">📧 邮箱</span>
        <span>{{ employee.email }}</span>
      </div>
      <div class="info-row">
        <span class="label">🏢 部门</span>
        <span>技术部</span>
      </div>
      <div class="info-row">
        <span class="label">📅 入职</span>
        <span>{{ employee.create_time?.split(' ')[0] }}</span>
      </div>
      <div class="info-row">
        <span class="label">📌 状态</span>
        <span :class="{ disabled: employee.status === 2 }">
          {{ employee.status === 1 ? '启用' : '禁用' }}
        </span>
      </div>
    </div>

    <div class="stats-section" v-if="employee">
      <div class="section-title">📊 个人任务统计</div>
      <div class="stats-grid">
        <div class="stat-item">
          <div class="stat-num">{{ employee.task_stats?.pending || 0 }}</div>
          <div class="stat-label">待处理</div>
        </div>
        <div class="stat-item">
          <div class="stat-num blue">{{ employee.task_stats?.in_progress || 0 }}</div>
          <div class="stat-label">进行中</div>
        </div>
        <div class="stat-item">
          <div class="stat-num green">{{ employee.task_stats?.completed || 0 }}</div>
          <div class="stat-label">已完成</div>
        </div>
        <div class="stat-item">
          <div class="stat-num gray">{{ employee.task_stats?.closed || 0 }}</div>
          <div class="stat-label">已关闭</div>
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
import { useRoute } from 'vue-router'
import { useEmployeeStore } from '@/stores/employee'

const route = useRoute()
const employeeStore = useEmployeeStore()

const employee = ref(null)
const showEditDialog = ref(false)

onMounted(() => {
  employee.value = employeeStore.getEmployeeById(route.params.id)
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

.back-btn, .edit-btn { font-size: 16px; }
.edit-btn { color: #1890ff; }
.navbar-title { font-size: 18px; font-weight: 600; }

.profile-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 40px 20px;
  text-align: center;
  color: white;
}

.avatar { font-size: 60px; margin-bottom: 12px; }
.name { font-size: 22px; font-weight: 600; margin-bottom: 4px; }
.position { font-size: 14px; opacity: 0.9; }

.info-section, .stats-section {
  background: white;
  margin: 12px 16px;
  border-radius: 12px;
  padding: 16px;
}

.info-row {
  display: flex;
  justify-content: space-between;
  padding: 12px 0;
  border-bottom: 1px solid #f0f0f0;
}

.info-row:last-child { border: none; }
.label { color: #999; }

.disabled { color: #f5222d; }

.section-title {
  font-size: 15px;
  font-weight: 600;
  margin-bottom: 12px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
}

.stat-item {
  text-align: center;
  padding: 10px;
  background: #f5f5f5;
  border-radius: 8px;
}

.stat-num {
  font-size: 20px;
  font-weight: 700;
  color: #faad14;
}

.stat-num.blue { color: #1890ff; }
.stat-num.green { color: #52c41a; }
.stat-num.gray { color: #999; }

.stat-label { font-size: 12px; color: #666; margin-top: 4px; }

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