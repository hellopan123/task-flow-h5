import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi } from '@/api'

// 从 localStorage 读取用户信息
const getStoredUserInfo = () => {
  try {
    const stored = localStorage.getItem('userInfo')
    return stored ? JSON.parse(stored) : null
  } catch (e) {
    return null
  }
}

export const useUserStore = defineStore('user', () => {
  const userInfo = ref(getStoredUserInfo()) // 从 localStorage 初始化
  const token = ref(localStorage.getItem('token') || '')
  const refreshToken = ref(localStorage.getItem('refreshToken') || '')

  const isLoggedIn = computed(() => !!token.value)

  function setUserInfo(info) {
    userInfo.value = info
    // 存储到 localStorage
    if (info) {
      localStorage.setItem('userInfo', JSON.stringify(info))
    } else {
      localStorage.removeItem('userInfo')
    }
  }

  function setToken(newToken, newRefreshToken = '') {
    token.value = newToken
    localStorage.setItem('token', newToken)
    if (newRefreshToken) {
      refreshToken.value = newRefreshToken
      localStorage.setItem('refreshToken', newRefreshToken)
    }
  }

  function logout() {
    userInfo.value = null
    token.value = ''
    refreshToken.value = ''
    localStorage.removeItem('token')
    localStorage.removeItem('refreshToken')
    localStorage.removeItem('userInfo')
  }

  // 登录
  async function login(phone, password) {
    try {
      const result = await authApi.loginWithPassword({ phone, password })
      setToken(result.access_token, result.refresh_token)
      setUserInfo(result.user_info)
      return result.user_info
    } catch (error) {
      console.error('登录失败:', error)
      throw error
    }
  }

  // 手机验证码登录
  async function phoneLogin(phone, code) {
    try {
      const result = await authApi.phoneLogin({ phone, code })
      setToken(result.access_token, result.refresh_token)
      setUserInfo(result.user)
      return result.user
    } catch (error) {
      console.error('登录失败:', error)
      throw error
    }
  }

  // 注册
  async function register(phone, password, code, nickname) {
    try {
      const result = await authApi.register({ phone, password, code, nickname })
      setToken(result.access_token, result.refresh_token)
      setUserInfo(result.user)
      return result.user
    } catch (error) {
      console.error('注册失败:', error)
      throw error
    }
  }

  // 发送验证码
  async function sendSmsCode(phone, type = 'login') {
    return await authApi.sendSmsCode(phone, type)
  }

  // 获取用户信息
  async function fetchUserInfo() {
    try {
      const user = await authApi.getProfile()
      setUserInfo(user)
      return user
    } catch (error) {
      console.error('获取用户信息失败:', error)
      throw error
    }
  }

  // 更新个人资料
  async function updateProfile(params) {
    try {
      const user = await authApi.updateProfile(params)
      setUserInfo(user)
      return user
    } catch (error) {
      console.error('更新资料失败:', error)
      throw error
    }
  }

  // 修改密码
  async function changePassword(oldPassword, newPassword) {
    try {
      await authApi.changePassword({ oldPassword, newPassword })
    } catch (error) {
      console.error('修改密码失败:', error)
      throw error
    }
  }

  // 登出
  async function handleLogout() {
    try {
      await authApi.logout()
    } catch (error) {
      console.error('登出失败:', error)
    } finally {
      logout()
    }
  }

  return {
    userInfo,
    token,
    refreshToken,
    isLoggedIn,
    setUserInfo,
    setToken,
    logout,
    login,
    phoneLogin,
    register,
    sendSmsCode,
    fetchUserInfo,
    updateProfile,
    changePassword,
    handleLogout
  }
})