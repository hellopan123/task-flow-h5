<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="navbar">
      <button class="back-btn" @click="$router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">消息通知</span>
      <button class="read-all" @click="handleReadAll" v-if="unreadCount > 0">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M5 13l4 4L19 7"/>
        </svg>
        全部已读
      </button>
      <span v-else class="placeholder"></span>
    </div>

    <div class="tab-switch">
      <div class="tab-item" :class="{ active: currentTab === 'all' }" @click="changeTab('all')">全部</div>
      <div class="tab-item" :class="{ active: currentTab === 'unread' }" @click="changeTab('unread')">未读</div>
      <div class="tab-item" :class="{ active: currentTab === 'read' }" @click="changeTab('read')">已读</div>
    </div>

    <div class="notification-list">
      <div
        v-for="item in notifications"
        :key="item.id"
        class="notification-item"
        :class="{ unread: item.is_read === 2 }"
        @click="handleRead(item)"
      >
        <div class="notif-icon" :class="getIconClass(item.notification_type)">
          <svg v-if="item.notification_type === 1" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/>
          </svg>
          <svg v-else-if="item.notification_type === 2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M22 17H2a3 3 0 003 3h14a3 3 0 003-3zM11.4 2v3.9l2 2V4.1l-2-2zm1 6.1l1.4 1.4 2.6-2.6-1.4-1.4-2.6 2.6zM2 11.4V13l3.9 2 2-3.9-3.9-1z"/>
          </svg>
          <svg v-else-if="item.notification_type === 3" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/>
            <circle cx="9" cy="7" r="4"/>
            <path d="M23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/>
          </svg>
          <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/>
          </svg>
        </div>
        <div class="notif-content">
          <div class="notif-title">{{ item.title }}</div>
          <div class="notif-body">{{ item.content }}</div>
          <div class="notif-time">{{ item.create_time }}</div>
        </div>
      </div>
      <!-- 加载中提示 -->
      <div class="loading-tip" v-if="loading">
        <span>加载中...</span>
      </div>
      <!-- 没有更多提示 -->
      <div class="no-more-tip" v-if="!hasMore && notifications.length > 0">
        <span>没有更多了</span>
      </div>
      <div class="empty" v-if="!notifications.length">暂无通知</div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useNotificationStore } from '@/stores/notification'
import { showLoadingToast, closeToast } from 'vant'

const notificationStore = useNotificationStore()
const currentTab = ref('all')
const page = ref(1)
const limit = ref(20)
const loading = ref(false)
const hasMore = ref(true)

const notifications = computed(() => notificationStore.notifications)
const unreadCount = ref(0)

// 切换tab
const changeTab = (tab) => {
  page.value = 1
  hasMore.value = true
  showLoadingToast()
  currentTab.value = tab
  //获取数据列表
  notificationStore.fetchNotifications({
    is_read: tab === 'all' ? undefined : (tab === 'unread' ? 2 : 1),
    page: page.value,
    limit: limit.value,
  }).then(
    (res) => {
      setTimeout(() => {
        closeToast();
      }, 200);
    }
  );
}

// 加载更多数据
const loadMore = async () => {
  if (loading.value || !hasMore.value) return

  loading.value = true
  const nextPage = page.value + 1

  try {
    const res = await notificationStore.fetchNotificationsLoadMore({
      is_read: currentTab.value === 'all' ? undefined : (currentTab.value === 'unread' ? 2 : 1),
      page: nextPage,
      limit: limit.value,
    })

    if (res && res.length > 0) {
      page.value = nextPage
      if (res.length < limit.value) {
        hasMore.value = false
      }
    } else {
      hasMore.value = false
    }
  } catch (e) {
    console.log('加载更多失败', e.message)
  } finally {
    loading.value = false
  }
}

// 滚动检测
const handleScroll = () => {
  const scrollTop = window.scrollY || document.documentElement.scrollTop
  const windowHeight = window.innerHeight || document.documentElement.clientHeight
  const documentHeight = document.documentElement.scrollHeight

  if (scrollTop + windowHeight >= documentHeight - 100) {
    loadMore()
  }
}
const getIconClass = (type) => {
  const map = { 1: 'icon-bell', 2: 'icon-announce', 3: 'icon-team' }
  return map[type] || 'icon-bell'
}
// 点击通知项
const handleRead = (item) => {
  notificationStore.markAsRead(item.id)
}

// 全部已读
const handleReadAll = () => {
  showLoadingToast();
  notificationStore.markAllAsRead()
  closeToast();
}

// 初始化获取通知列表
onMounted(() => {
  notificationStore.fetchNotifications()
  unreadCount.value = notificationStore.getUnreadCount()
  window.addEventListener('scroll', handleScroll)
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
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
  padding: 20px 16px 20px;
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

.read-all {
  display: flex;
  align-items: center;
  gap: 4px;
  color: white;
  font-size: 14px;
  font-weight: 500;
  background: rgba(255, 255, 255, 0.2);
  padding: 8px 14px;
  border-radius: 20px;
}

.read-all svg {
  width: 14px;
  height: 14px;
}

.placeholder {
  width: 80px;
}

.tab-switch {
  position: relative;
  z-index: 10;
  display: flex;
  background: white;
  margin: 16px;
  border-radius: 12px;
  padding: 4px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
}

.tab-item {
  flex: 1;
  padding: 10px 0;
  font-size: 14px;
  color: #666;
  text-align: center;
  border-radius: 8px;
  transition: all 0.2s;
}

.tab-item.active {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  font-weight: 500;
}

.notification-list {
  position: relative;
  z-index: 10;
  padding: 0 16px;
}

.notification-item {
  background: white;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 12px;
  display: flex;
  gap: 14px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
  transition: transform 0.2s, box-shadow 0.2s;
}

.notification-item:active {
  transform: scale(0.98);
}

.notification-item.unread {
  background: linear-gradient(135deg, #e6f7ff 0%, #f0f9ff 100%);
  border-left: 3px solid #1890ff;
}

.notif-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  background: linear-gradient(135deg, #f5f7fa 0%, #e8ecf1 100%);
}

.notif-icon svg {
  width: 22px;
  height: 22px;
  color: #667eea;
}

.notif-icon.icon-bell {
  background: linear-gradient(135deg, #fff7e6 0%, #ffe7ba 100%);
}
.notif-icon.icon-bell svg { color: #fa8c16; }

.notif-icon.icon-announce {
  background: linear-gradient(135deg, #e6f7ff 0%, #bae7ff 100%);
}
.notif-icon.icon-announce svg { color: #1890ff; }

.notif-icon.icon-team {
  background: linear-gradient(135deg, #f6ffed 0%, #d9f7be 100%);
}
.notif-icon.icon-team svg { color: #52c41a; }

.notif-content {
  flex: 1;
  min-width: 0;
}

.notif-title {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a2e;
  margin-bottom: 6px;
}

.notif-body {
  font-size: 13px;
  color: #666;
  margin-bottom: 8px;
  line-height: 1.5;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.notif-time {
  font-size: 12px;
  color: #999;
}

.loading-tip,
.no-more-tip {
  text-align: center;
  padding: 16px;
  color: #999;
  font-size: 13px;
}

.empty {
  text-align: center;
  padding: 60px 20px;
  color: #999;
  font-size: 14px;
  position: relative;
  z-index: 10;
}
</style>