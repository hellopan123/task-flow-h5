<template>
  <div class="app-layout">
    <div class="app-content">
      <router-view />
    </div>

    <div class="app-tabbar" v-if="showTabbar">
      <div
        v-for="tab in tabs"
        :key="tab.path"
        class="tab-item"
        :class="{ active: currentPath === tab.path }"
        @click="handleTabClick(tab.path)"
      >
        <span class="tab-icon">{{ tab.icon }}</span>
        <span class="tab-label">{{ tab.label }}</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useNotificationStore } from '@/stores/notification'

const route = useRoute()
const router = useRouter()
const notificationStore = useNotificationStore()

const tabs = [
  { path: '/home', label: '首页', icon: '🏠' },
  { path: '/projects', label: '项目', icon: '📁' },
  { path: '/tasks', label: '任务', icon: '✓' },
  { path: '/employees', label: '员工', icon: '👥' },
  { path: '/profile', label: '我的', icon: '👤' }
]

const showTabbar = computed(() => {
  const tabbarPaths = ['/home', '/projects', '/tasks', '/employees', '/profile']
  return tabbarPaths.some(path => route.path.startsWith(path))
})

const currentPath = computed(() => route.path)

const handleTabClick = (path) => {
  router.push(path)
}

watch(() => route.path, () => {
  notificationStore.fetchNotifications()
})
</script>

<style scoped>
.app-layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: #f5f5f5;
}

.app-content {
  flex: 1;
  padding-bottom: 60px;
  overflow-y: auto;
}

.app-tabbar {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: 60px;
  background: white;
  display: flex;
  border-top: 1px solid #eee;
  box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05);
  z-index: 100;
}

.tab-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 4px;
  cursor: pointer;
  transition: color 0.2s;
}

.tab-item.active {
  color: #1890ff;
}

.tab-icon {
  font-size: 20px;
}

.tab-label {
  font-size: 12px;
}
</style>