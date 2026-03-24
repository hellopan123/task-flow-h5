import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useUserStore = defineStore('user', () => {
  const userInfo = ref(null)
  const token = ref(localStorage.getItem('token') || '')

  const isLoggedIn = computed(() => !!token.value)

  function setUserInfo(info) {
    userInfo.value = info
  }

  function setToken(newToken) {
    token.value = newToken
    localStorage.setItem('token', newToken)
  }

  function logout() {
    userInfo.value = null
    token.value = ''
    localStorage.removeItem('token')
  }

  // 模拟登录
  function login(phone, password) {
    // 模拟数据
    const mockUser = {
      id: 1,
      phone: phone,
      nickname: '张三',
      avatar: '',
      email: 'zhangsan@example.com',
      position: '产品经理',
      dept_id: 1,
      status: 1
    }
    setUserInfo(mockUser)
    setToken('mock-token-' + Date.now())
    return mockUser
  }

  // 模拟注册
  function register(phone, password, code) {
    const mockUser = {
      id: Date.now(),
      phone: phone,
      nickname: '新用户',
      avatar: '',
      email: '',
      position: '',
      dept_id: 0,
      status: 1
    }
    setUserInfo(mockUser)
    setToken('mock-token-' + Date.now())
    return mockUser
  }

  return {
    userInfo,
    token,
    isLoggedIn,
    setUserInfo,
    setToken,
    logout,
    login,
    register
  }
})