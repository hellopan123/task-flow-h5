import { request } from '@/utils/request'
import { get } from 'vant/lib/utils'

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
  // 更新任务状态
  updateTaskStatus:(params) => request.post('/task/update_status',params),
  // 批量添加
  batchCreateTask:(params) => request.post('/task/batch',params),
  // 上传附件
  uploadAttachment:(params) => request.post('/task/attachment/upload',params,{headers:{'Content-Type':'multipart/form-data'}}),
  // 删除附件
  deleteAttachment:(params) => request.post('/task/attachment/delete',params),
  // 获取附件列表
  getAttachmentList:(params) => request.post('/task/attachments',params),

  //  获取任务指标
  getListStats: (params) => request.get('/task/list_stats', params),


}