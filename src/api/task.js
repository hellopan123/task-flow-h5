import { request } from '@/utils/request'

export const taskApi = {
  // 获取用户任务统计
  getStatsByOwnerId: (owner_id) => request.get('/task/stats', {owner_id}),
}