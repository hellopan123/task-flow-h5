import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useNotificationStore = defineStore('notification', () => {
  const notifications = ref([])
  const unreadCount = ref(0)

  const mockNotifications = [
    {
      id: 1,
      user_id: 1,
      title: '任务指派通知',
      content: '您有一个新任务：完成用户登录功能',
      notification_type: 1,
      is_read: 2,
      read_time: null,
      related_type: 'task',
      related_id: 1,
      create_time: '2024-03-15 10:30:00'
    },
    {
      id: 2,
      user_id: 1,
      title: '任务完成通知',
      content: '任务"购物车功能开发"已完成，等待审核',
      notification_type: 1,
      is_read: 2,
      read_time: null,
      related_type: 'task',
      related_id: 3,
      create_time: '2024-03-14 15:20:00'
    },
    {
      id: 3,
      user_id: 1,
      title: '审核通过通知',
      content: '您的任务"APP启动页设计"已审核通过',
      notification_type: 1,
      is_read: 1,
      read_time: '2024-03-13 10:00:00',
      related_type: 'task',
      related_id: 4,
      create_time: '2024-03-12 18:00:00'
    },
    {
      id: 4,
      user_id: 1,
      title: '系统公告',
      content: '系统将于本周六进行维护升级',
      notification_type: 2,
      is_read: 1,
      read_time: '2024-03-10 09:00:00',
      related_type: 'system',
      related_id: 0,
      create_time: '2024-03-09 08:00:00'
    }
  ]

  function fetchNotifications() {
    notifications.value = mockNotifications
    unreadCount.value = mockNotifications.filter(n => n.is_read === 2).length
    return mockNotifications
  }

  function markAsRead(id) {
    const notification = notifications.value.find(n => n.id === id)
    if (notification && notification.is_read === 2) {
      notification.is_read = 1
      notification.read_time = new Date().toISOString()
      unreadCount.value = notifications.value.filter(n => n.is_read === 2).length
    }
  }

  function markAllAsRead() {
    notifications.value.forEach(n => {
      n.is_read = 1
      n.read_time = new Date().toISOString()
    })
    unreadCount.value = 0
  }

  return {
    notifications,
    unreadCount,
    fetchNotifications,
    markAsRead,
    markAllAsRead
  }
})