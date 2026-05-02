import { defineStore } from 'pinia'
import { ref } from 'vue'
import { notificationApi} from '@/api'
import { showToast } from 'vant'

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

  // 获取通知列表
  async function fetchNotifications(params) {
    try{
      const res = await notificationApi.getList(params);
      notifications.value = res.list
      return notifications.value
    }catch(e){
      console.log('获取通知列表失败', e.message)
    }
  }

  // 加载更多通知列表
  async function fetchNotificationsLoadMore(params) {
    try{
      const res = await notificationApi.getList(params);
      if (res.list && res.list.length > 0) {
        notifications.value = [...notifications.value, ...res.list]
      }
      return res.list || []
    }catch(e){
      console.log('获取通知列表失败', e.message)
      return []
    }
  }

  // 标记通知为已读
  async function markAsRead(id) {
    try{
      const res = await notificationApi.markRead({id});
      const notification = notifications.value.find(n => n.id === id)
      if (notification && notification.is_read === 2) {
        notification.is_read = 1
        notification.read_time = new Date().toISOString()
      }
    }catch(e){
      showToast(e.message || '标记为已读失败');
    }
  }

  // 标记所有通知为已读
  async function markAllAsRead() {
    try{
      const res = await notificationApi.markAllRead({});
      notifications.value.forEach(n => {
        n.is_read = 1
        n.read_time = new Date().toISOString()
      })
    }catch(e){
      showToast(e.message || '标记为已读失败');
    }
  }

  async function getUnreadCount() {
    try{
      const res = await notificationApi.unreadCount({});
      unreadCount.value = res.count || 0
      return unreadCount.value
    }catch(e){
      showToast(e.message || '获取未读通知数量失败');
    }
  }
  return {
    notifications,
    unreadCount,
    fetchNotifications,
    fetchNotificationsLoadMore,
    markAsRead,
    markAllAsRead,
    getUnreadCount
  }
})