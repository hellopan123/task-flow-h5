<template>
  <div class="page-container">
    <div class="profile-header">
      <div class="header-content">
        <div class="avatar">👤</div>
        <div class="user-info">
          <div class="nickname">{{ userStore.userInfo?.nickname || '用户' }}</div>
          <div class="position">{{ userStore.userInfo?.position || '产品经理' }}</div>
        </div>
        <button class="edit-profile-btn" @click="$router.push('/profile/edit')">编辑资料</button>
      </div>
    </div>

    <!-- 统计 -->
    <div class="stats-card">
      <div class="stats-title">📊 我的统计</div>
      <div class="stats-grid">
        <div class="stat-item">
          <div class="stat-num">5</div>
          <div class="stat-label">待处理</div>
        </div>
        <div class="stat-item">
          <div class="stat-num blue">3</div>
          <div class="stat-label">进行中</div>
        </div>
        <div class="stat-item">
          <div class="stat-num green">12</div>
          <div class="stat-label">已完成</div>
        </div>
        <div class="stat-item">
          <div class="stat-num">20</div>
          <div class="stat-label">总数</div>
        </div>
      </div>
    </div>

    <!-- 菜单列表 -->
    <div class="menu-section">
      <div class="menu-item" @click="$router.push('/profile/edit')">
        <span>👤 个人资料</span>
        <span>▶</span>
      </div>
      <div class="menu-item" @click="$router.push('/profile/password')">
        <span>🔐 修改密码</span>
        <span>▶</span>
      </div>
      <div class="menu-item" @click="$router.push('/notifications')">
        <span>🔔 消息通知</span>
        <span class="badge" v-if="unreadCount">{{ unreadCount }}</span>
      </div>
    </div>

    <div class="menu-section">
      <div class="menu-item" @click="$router.push('/projects')">
        <span>📁 项目管理</span>
        <span>▶</span>
      </div>
      <div class="menu-item">
        <span>🏢 部门管理</span>
        <span>▶</span>
      </div>
      <div class="menu-item">
        <span>⚙️ 系统设置</span>
        <span>▶</span>
      </div>
    </div>

    <button class="logout-btn" @click="handleLogout">退出登录</button>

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
      <div class="tab-item" @click="$router.push('/employees')">
        <span class="tab-icon">👥</span>
        <span class="tab-label">员工</span>
      </div>
      <div class="tab-item active">
        <span class="tab-icon">👤</span>
        <span class="tab-label">我的</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { useNotificationStore } from '@/stores/notification'

const router = useRouter()
const userStore = useUserStore()
const notificationStore = useNotificationStore()

const unreadCount = computed(() => notificationStore.unreadCount)

const handleLogout = () => {
  userStore.logout()
  router.push('/')
}

notificationStore.fetchNotifications()
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f5f5f5;
  padding-bottom: 70px;
}

.profile-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 60px 16px 30px;
  color: white;
}

.header-content {
  display: flex;
  align-items: center;
  gap: 16px;
}

.avatar {
  width: 60px;
  height: 60px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 30px;
}

.user-info { flex: 1; }
.nickname { font-size: 20px; font-weight: 600; }
.position { font-size: 14px; opacity: 0.9; margin-top: 4px; }

.edit-profile-btn {
  padding: 8px 16px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  color: white;
  font-size: 13px;
}

.stats-card {
  background: white;
  margin: -20px 16px 12px;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.stats-title {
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

.stat-label { font-size: 12px; color: #666; margin-top: 4px; }

.menu-section {
  background: white;
  margin: 0 16px 12px;
  border-radius: 12px;
  overflow: hidden;
}

.menu-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 14px 16px;
  border-bottom: 1px solid #f0f0f0;
  cursor: pointer;
}

.menu-item:last-child { border: none; }

.badge {
  background: #f5222d;
  color: white;
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 10px;
}

.logout-btn {
  display: block;
  width: calc(100% - 32px);
  margin: 20px 16px;
  padding: 14px;
  background: white;
  border-radius: 8px;
  color: #f5222d;
  font-size: 15px;
  text-align: center;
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