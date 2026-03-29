import { request } from '@/utils/request'

export const memberApi = {
  // 获取员工列表
  getList: (params) => request.get('/member/list', params),

  // 获取员工信息
  getInfo: (id) => request.get('/member/info', {id}),
  // 搜索员工
  search: (keyword) => request.get('/member/search', { keyword }),

  // 添加员工
  add: (params) => request.post('/member/add', params),

  // 移除员工
  remove: (userId) => request.post('/member/remove', { user_id: userId }),

  // 搜索用户
  searchUser: (keyword) => request.get('/member/search_user', { keyword }),

  // 更新员工信息
  update: (params) => request.post('/member/update', params),
}