import { request } from '@/utils/request'

export const notificationApi = {
  // 获取员工列表
  getList: (params) => request.get('/notification/list', params),
  
  // 获取未读通知数量
  unreadCount: (params) => request.get('/notification/unread_count', params),

  // 标记通知为已读
  markRead: (params) => request.post('/notification/mark_read', params),  

  // 标记所有通知为已读
  markAllRead: (params) => request.post('/notification/mark_all_read', params),

  // 删除通知
  delete: (params) => request.post('/notification/delete', params),
}