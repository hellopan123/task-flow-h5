import { request } from '@/utils/request'

export const authApi = {
  // 手机号登录
  phoneLogin: (params) => request.post('/auth/login', params),

  // 账号密码登录
  loginWithPassword: (params) => request.post('/auth/login', params),

  // 注册
  register: (params) => request.post('/auth/register', params),

  // 发送验证码
  sendSmsCode: (phone, type = 'login') => request.post('/auth/send_code', { phone, type }),

  // 登出
  logout: () => request.post('/auth/logout'),

  // 获取用户信息
  getProfile: () => request.get('/user/info'),

  // 更新个人资料
  updateProfile: (params) => request.post('/user/update_profile', params),

  // 修改密码
  changePassword: (params) => request.post('/auth/change_password', {
    old_password: params.oldPassword,
    new_password: params.newPassword,
  }),

  // 忘记密码
  forgotPassword: (phone, code, newPassword) => request.post('/auth/forgot_password', {
    phone,
    code,
    new_password: newPassword
  }),

  // 刷新Token
  refreshToken: (refreshToken) => request.post('/auth/refresh_token', {
    refresh_token: refreshToken
  }),
}