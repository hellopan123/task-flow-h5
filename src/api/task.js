import { request } from '@/utils/request'

export const taskApi = {
  // 获取用户任务统计
  getStatsByOwnerId: (owner_id) => request.get('/task/stats', {owner_id}),
  // 获取
  getList: (params) => request.get('/task/list', params),
  // 获取详情
  getDetail: (id) => request.get('/task/detail', {id}),
  // 获取详情
  createTask: (params) => request.post('/task/create', params),
  // 更新负责人
  updateTaskOwner:(params) => request.post('/task/assign',params),
  // 批量添加
  batchCreateTask:(params) => request.post('/task/batch',params),
}