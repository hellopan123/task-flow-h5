<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="profile-header">
      <div class="header-content">
        <div class="avatar">
          {{ userStore.userInfo?.nickname?.charAt(0) || '用户' }}
        </div>
        <div class="user-info">
          <div class="nickname">{{ userStore.userInfo?.nickname || '用户' }}</div>
          <div class="position">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="2" y="7" width="20" height="14" rx="2" ry="2"/>
              <path d="M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16"/>
            </svg>
            {{ userStore.userInfo?.position || '产品经理' }}
          </div>
        </div>
        <button class="edit-profile-btn" @click="$router.push('/profile/edit')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/>
            <path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/>
          </svg>
          编辑资料
        </button>
      </div>
    </div>

    <!-- 统计 -->
    <div class="stats-card">
      <div class="stats-header">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <path d="M18 20V10"/>
          <path d="M12 20V4"/>
          <path d="M6 20v-6"/>
        </svg>
        <span>我的统计</span>
      </div>
      <div class="stats-grid">
        <div class="stat-item">
          <div class="stat-ring pending">
            <span class="stat-num">{{ listStats.pending || 0 }}</span>
          </div>
          <span class="stat-label">待处理</span>
        </div>
        <div class="stat-item">
          <div class="stat-ring progress">
            <span class="stat-num">{{ listStats.in_progress || 0 }}</span>
          </div>
          <span class="stat-label">进行中</span>
        </div>
        <div class="stat-item">
          <div class="stat-ring completed">
            <span class="stat-num">{{ listStats.completed || 0 }}</span>
          </div>
          <span class="stat-label">已完成</span>
        </div>
        <div class="stat-item">
          <div class="stat-ring total">
            <span class="stat-num">{{ listStats.total || 0 }}</span>
          </div>
          <span class="stat-label">总任务</span>
        </div>
      </div>
    </div>

    <!-- 菜单列表 -->
    <div class="menu-section">
      <div class="menu-title">账户设置</div>
      <div class="menu-item" @click="$router.push('/profile/edit')">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
            <circle cx="12" cy="7" r="4"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >个人资料</span>
        </div>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div>
      <div class="menu-item" @click="$router.push('/profile/password')">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
            <path d="M7 11V7a5 5 0 0110 0v4"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >修改密码</span>
        </div>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div>
      <div class="menu-item" @click="$router.push('/notifications')">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9"/>
            <path d="M13.73 21a2 2 0 01-3.46 0"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >消息通知</span>
        </div>
        <span class="badge" v-if="unreadCount">{{ unreadCount }}</span>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div>
    </div>

    <div class="menu-section">
      <div class="menu-title">其他</div>
      <div class="menu-item" @click="$router.push('/projects')">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M22 19a2 2 0 01-2 2H4a2 2 0 01-2-2V5a2 2 0 012-2h5l2 3h9a2 2 0 012 2z"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >项目管理</span>
        </div>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div>
      <!-- <div class="menu-item">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <rect x="2" y="7" width="20" height="14" rx="2" ry="2"/>
            <path d="M16 21V5a2 2 0 00-2-2h-4a2 2 0 00-2 2v16"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >部门管理</span>
        </div>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div> -->
      <div class="menu-item">
        <div class="menu-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <circle cx="12" cy="12" r="3"/>
            <path d="M19.4 15a1.65 1.65 0 00.33 1.82l.06.06a2 2 0 010 2.83 2 2 0 01-2.83 0l-.06-.06a1.65 1.65 0 00-1.82-.33 1.65 1.65 0 00-1 1.51V21a2 2 0 01-2 2 2 2 0 01-2-2v-.09A1.65 1.65 0 009 19.4a1.65 1.65 0 00-1.82.33l-.06.06a2 2 0 01-2.83 0 2 2 0 010-2.83l.06-.06a1.65 1.65 0 00.33-1.82 1.65 1.65 0 00-1.51-1H3a2 2 0 01-2-2 2 2 0 012-2h.09A1.65 1.65 0 004.6 9a1.65 1.65 0 00-.33-1.82l-.06-.06a2 2 0 010-2.83 2 2 0 012.83 0l.06.06a1.65 1.65 0 001.82.33H9a1.65 1.65 0 001-1.51V3a2 2 0 012-2 2 2 0 012 2v.09a1.65 1.65 0 001 1.51 1.65 1.65 0 001.82-.33l.06-.06a2 2 0 012.83 0 2 2 0 010 2.83l-.06.06a1.65 1.65 0 00-.33 1.82V9a1.65 1.65 0 001.51 1H21a2 2 0 012 2 2 2 0 01-2 2h-.09a1.65 1.65 0 00-1.51 1z"/>
          </svg>
        </div>
        <div class="menu-text">
          <span class="menu-text-text" >系统设置</span>
        </div>
        <svg class="menu-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M9 18l6-6-6-6"/>
        </svg>
      </div>
    </div>

    <button class="logout-btn" @click="handleLogout">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
        <path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4"/>
        <polyline points="16,17 21,12 16,7"/>
        <line x1="21" y1="12" x2="9" y2="12"/>
      </svg>
      退出登录
    </button>

    <TabBar />
  </div>
</template>

<script setup>
import { onMounted, ref ,computed} from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { useTaskStore } from '@/stores/task'
import { useNotificationStore } from '@/stores/notification'
import TabBar from '@/components/TabBar.vue'

const router = useRouter()
const userStore = useUserStore()
const taskStore = useTaskStore()
const notificationStore = useNotificationStore()

const unreadCount = computed(() => notificationStore.unreadCount)
const listStats = computed(() => taskStore.listStats)
const handleLogout = () => {
  userStore.logout()
  router.push('/')
}
onMounted(() => {
  notificationStore.getUnreadCount();
  taskStore.fetchListStats();
})
</script>

<style scoped>
.page-container {
  min-height: calc(100vh - 72px);
  background: #f8fafc;
  padding-bottom: 92px;
  position: relative;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 300px;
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

.profile-header {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 60px 16px 40px;
  color: white;
}

.header-content {
  display: flex;
  align-items: center;
  gap: 14px;
}

.avatar {
  width: 64px;
  height: 64px;
  background: rgba(255, 255, 255, 0.25);
  border-radius: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 26px;
  font-weight: 600;
  flex-shrink: 0;
}

.user-info {
  flex: 1;
}

.nickname {
  font-size: 20px;
  font-weight: 700;
  margin-bottom: 6px;
}

.position {
  font-size: 13px;
  opacity: 0.9;
  display: flex;
  align-items: center;
  gap: 6px;
}

.position svg {
  width: 14px;
  height: 14px;
}

.edit-profile-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 10px 16px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 24px;
  color: white;
  font-size: 13px;
  font-weight: 500;
  border: none;
  cursor: pointer;
}

.edit-profile-btn svg {
  width: 16px;
  height: 16px;
}

.stats-card {
  position: relative;
  z-index: 10;
  background: white;
  margin: -20px 16px 16px;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
}

.stats-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin-bottom: 16px;
}

.stats-header svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
}

.stat-item {
  text-align: center;
}

.stat-ring {
  width: 52px;
  height: 52px;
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

.stat-ring.total {
  background: linear-gradient(135deg, #f5f5f5 0%, #e8e8e8 100%);
}

.stat-num {
  font-size: 18px;
  font-weight: 700;
  color: #333;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

.menu-section {
  position: relative;
  z-index: 10;
  background: white;
  margin: 0 16px 12px;
  border-radius: 16px;
  overflow: hidden;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.menu-title {
  padding: 14px 20px 10px;
  font-size: 13px;
  font-weight: 600;
  color: #999;
  letter-spacing: 0.5px;
}

.menu-item {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px 20px;
  cursor: pointer;
  transition: background 0.2s;
}

.menu-item:active {
  background: #fafafa;
}

.menu-icon {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.menu-icon svg {
  width: 18px;
  height: 18px;
  color: white;
}

.menu-text {
  flex: 1;
  font-size: 15px;
  color: #333;
}
.menu-text-text{
  display: block;
  text-align: left;
}
.menu-arrow {
  width: 18px;
  height: 18px;
  color: #ccc;
  flex-shrink: 0;
}

.badge {
  background: #f5222d;
  color: white;
  font-size: 11px;
  padding: 3px 10px;
  border-radius: 20px;
  font-weight: 600;
  flex-shrink: 0;
}

.logout-btn {
  position: relative;
  z-index: 10;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  width: calc(100% - 32px);
  margin: 24px 16px;
  padding: 16px;
  background: white;
  border-radius: 14px;
  color: #f5222d;
  font-size: 15px;
  font-weight: 500;
  border: none;
  cursor: pointer;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.logout-btn svg {
  width: 20px;
  height: 20px;
}
</style>