import { request } from '@/utils/request'

export const requirementApi = {
  // 获取
  getList: (params) => request.get('/requirement/list', params),
  // 获取详情
  getDetail: (id) => request.get('/requirement/detail', {id}),
  // 获取详情
  create: (params) => request.post('/requirement/create', params),
}