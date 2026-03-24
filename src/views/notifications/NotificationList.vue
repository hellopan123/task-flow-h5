<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">消息通知</span>
      <span class="read-all" @click="handleReadAll" v-if="unreadCount">全部已读</span>
    </div>

    <div class="tab-switch">
      <div class="tab-item" :class="{ active: currentTab === 'all' }" @click="currentTab = 'all'">全部</div>
      <div class="tab-item" :class="{ active: currentTab === 'unread' }" @click="currentTab = 'unread'">未读</div>
      <div class="tab-item" :class="{ active: currentTab === 'read' }" @click="currentTab = 'read'">已读</div>
    </div>

    <div class="notification-list">
      <div
        v-for="item in filteredNotifications"
        :key="item.id"
        class="notification-item"
        :class="{ unread: item.is_read === 2 }"
        @click="handleRead(item)"
      >
        <div class="notif-icon">{{ getIcon(item.notification_type) }}</div>
        <div class="notif-content">
          <div class="notif-title">{{ item.title }}</div>
          <div class="notif-body">{{ item.content }}</div>
          <div class="notif-time">{{ item.create_time }}</div>
        </div>
      </div>
      <div class="empty" v-if="!filteredNotifications.length">暂无通知</div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useNotificationStore } from '@/stores/notification'

const notificationStore = useNotificationStore()
const currentTab = ref('all')

const notifications = computed(() => notificationStore.notifications)
const unreadCount = computed(() => notificationStore.unreadCount)

const filteredNotifications = computed(() => {
  if (currentTab.value === 'unread') {
    return notifications.value.filter(n => n.is_read === 2)
  } else if (currentTab.value === 'read') {
    return notifications.value.filter(n => n.is_read === 1)
  }
  return notifications.value
})

const getIcon = (type) => {
  const map = { 1: '🔔', 2: '📢', 3: '👥' }
  return map[type] || '🔔'
}

const handleRead = (item) => {
  notificationStore.markAsRead(item.id)
}

const handleReadAll = () => {
  notificationStore.markAllAsRead()
}

onMounted(() => {
  notificationStore.fetchNotifications()
})
</script>

<style scoped>
.page-container { min-height: 100vh; background: #f5f5f5; }

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }
.read-all { color: #1890ff; font-size: 14px; }

.tab-switch {
  display: flex;
  background: white;
  padding: 0 16px;
  border-bottom: 1px solid #eee;
}

.tab-item {
  padding: 12px 20px;
  font-size: 14px;
  color: #666;
  border-bottom: 2px solid transparent;
}

.tab-item.active {
  color: #1890ff;
  border-bottom-color: #1890ff;
}

.notification-list { padding: 12px 16px; }

.notification-item {
  background: white;
  border-radius: 12px;
  padding: 14px;
  margin-bottom: 10px;
  display: flex;
  gap: 12px;
}

.notification-item.unread {
  background: #e6f7ff;
}

.notif-icon { font-size: 24px; }
.notif-content { flex: 1; }
.notif-title { font-size: 15px; font-weight: 600; margin-bottom: 4px; }
.notif-body { font-size: 13px; color: #666; margin-bottom: 6px; }
.notif-time { font-size: 12px; color: #999; }

.empty { text-align: center; padding: 40px; color: #999; }
</style>