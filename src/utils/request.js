import axios from 'axios'
import { encrypt } from './encrypt'
import { useUserStore } from '@/stores/user'

const BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api'
const SECURE_KEY = import.meta.env.VITE_APP_ENCRYPT_SECURE_KEY || 'default-secret-key'
const APP_ID = import.meta.env.VITE_APP_ID || 'app_h5'

const instance = axios.create({
  baseURL: BASE_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
})

function formatToken(token) {
  if (!token) return ''
  return token.startsWith('Bearer ') ? token : `Bearer ${token}`
}

function getDeviceId() {
  let deviceId = localStorage.getItem('visitorId')
  if (!deviceId) {
    deviceId = 'h5_' + Date.now() + '_' + Math.random().toString(36).substring(2, 15)
    localStorage.setItem('visitorId', deviceId)
  }
  return deviceId
}

// 获取用户 store（在运行时避免 SSR 问题）
function getUserStore() {
  try {
    return useUserStore()
  } catch (e) {
    return null
  }
}

async function requestInterceptor(config) {
  const userStore = getUserStore()
  const now = Date.now()
  const nonce = encrypt.generateNonce()

  const requestData = config.method === 'get' ? config.params : config.data

  const signature = encrypt.generate(
    { ...(requestData || {}) },
    SECURE_KEY,
    {
      urlEncode: true,
      timestamp: String(now),
      nonce,
    },
  )

  const headerData = {
    sign: signature,
    timestamp: String(now),
    nonce,
    key: await encrypt.hash(
      { ...requestData, url: config.url, token: userStore?.token },
      SECURE_KEY,
    ),
  }

  if (!config.url?.includes('/common/captcha') && !config.url?.includes('/auth/login')) {
    config.headers.timestamp = headerData.timestamp
    config.headers.nonce = headerData.nonce
    config.headers.sign = signature
  }

  if (['post', 'put', 'patch', 'delete'].includes(config.method?.toLowerCase() || '')) {
    config.headers['Request-Id'] = headerData.key
  }

  config.headers['App-Id'] = APP_ID
  config.headers['Device-Id'] = getDeviceId()
  config.headers['Accept-Language'] = navigator.language || 'zh-CN'

  if (userStore?.token) {
    config.headers.Authorization = formatToken(userStore.token)
  }

  return config
}

instance.interceptors.request.use(requestInterceptor, (error) => {
  return Promise.reject(error)
})

instance.interceptors.response.use(
  (response) => {
    const { data } = response

    if (data.code === 0 || data.code === 200) {
      return data.data
    }

    if (data.code === 401) {
      const userStore = getUserStore()
      if (userStore) {
        userStore.logout()
      }
      // 显示提示并跳转登录页
      showToast('登录已过期，请重新登录')
      setTimeout(() => {
        window.location.href = '/login'
      }, 1500)
      return Promise.reject(new Error(data.msg || '未授权'))
    }

    showToast(data.msg || '请求失败')
    return Promise.reject(new Error(data.msg || '请求失败'))
  },
  (error) => {
    const status = error.response?.status
    let message = '网络错误，请稍后重试'

    if (status === 401) {
      const userStore = getUserStore()
      if (userStore) {
        userStore.logout()
      }
      message = '登录已过期，请重新登录'
      setTimeout(() => {
        window.location.href = '/login'
      }, 1500)
    } else if (status === 403) {
      message = '没有权限访问'
    } else if (status === 404) {
      message = '请求资源不存在'
    } else if (status === 500) {
      message = '服务器错误'
    } else if (status === 502 || status === 503) {
      message = '服务暂时不可用'
    }

    showToast(message)
    return Promise.reject(error)
  },
)

// 显示 Toast 的简单实现
function showToast(message) {
  // 可以使用项目现有的 Toast 组件，如果没有则使用 alert
  if (typeof uni !== 'undefined' && uni.showToast) {
    uni.showToast({ title: message, icon: 'none' })
  } else if (typeof vant !== 'undefined' && vant) {
    vant.Toast(message)
  } else {
    // 简单的 DOM Toast
    let toast = document.getElementById('api-toast')
    if (!toast) {
      toast = document.createElement('div')
      toast.id = 'api-toast'
      toast.style.cssText = `
        position: fixed;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        background: rgba(0,0,0,0.7);
        color: #fff;
        padding: 12px 24px;
        border-radius: 8px;
        z-index: 9999;
        font-size: 14px;
        max-width: 80%;
        text-align: center;
      `
      document.body.appendChild(toast)
    }
    toast.textContent = message
    toast.style.display = 'block'
    setTimeout(() => {
      toast.style.display = 'none'
    }, 2000)
  }
}

/**
 * 通用请求方法
 */
export const request = {
  get(url, params, config) {
    return instance.get(url, { params, ...config })
  },

  post(url, data, config) {
    return instance.post(url, data, config)
  },

  put(url, data, config) {
    return instance.put(url, data, config)
  },

  patch(url, data, config) {
    return instance.patch(url, data, config)
  },

  delete(url, params, config) {
    return instance.delete(url, { params, ...config })
  },
}

export default instance