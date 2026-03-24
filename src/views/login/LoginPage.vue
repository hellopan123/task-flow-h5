<template>
  <div class="login-page">
    <div class="login-header">
      <button class="back-btn" @click="$router.push('/')">←</button>
    </div>

    <div class="login-content">
      <div class="login-logo">
        <div class="logo-icon">✓</div>
        <h2>任务协作管理系统</h2>
      </div>

      <form @submit.prevent="handleLogin" class="login-form">
        <div class="form-item">
          <input
            v-model="loginForm.phone"
            type="text"
            placeholder="请输入手机号"
            class="form-input"
          />
        </div>

        <div class="form-item">
          <input
            v-model="loginForm.password"
            type="password"
            placeholder="请输入密码"
            class="form-input"
          />
        </div>

        <button type="submit" class="login-btn" :disabled="loading">
          {{ loading ? '登录中...' : '登 录' }}
        </button>
      </form>

      <div class="login-footer">
        <span>还没有账号?</span>
        <a @click="$router.push('/register')">立即注册</a>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const loginForm = ref({
  phone: '',
  password: ''
})

const loading = ref(false)

const handleLogin = async () => {
  if (!loginForm.value.phone || !loginForm.value.password) {
    alert('请输入手机号和密码')
    return
  }

  loading.value = true

  try {
    await new Promise(resolve => setTimeout(resolve, 500))
    userStore.login(loginForm.value.phone, loginForm.value.password)

    const redirect = route.query.redirect || '/home'
    router.push(redirect)
  } catch (error) {
    alert('登录失败，请重试')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  display: flex;
  flex-direction: column;
}

.login-header {
  padding: 20px;
}

.back-btn {
  color: white;
  font-size: 24px;
  padding: 8px;
}

.login-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px 20px;
}

.login-logo {
  text-align: center;
  color: white;
  margin-bottom: 50px;
}

.logo-icon {
  width: 60px;
  height: 60px;
  background: white;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 30px;
  color: #667eea;
  margin: 0 auto 16px;
}

.login-logo h2 {
  font-size: 22px;
  font-weight: 600;
}

.login-form {
  width: 100%;
  max-width: 320px;
}

.form-item {
  margin-bottom: 16px;
}

.form-input {
  width: 100%;
  padding: 14px 16px;
  border-radius: 25px;
  font-size: 15px;
  background: rgba(255, 255, 255, 0.95);
}

.form-input::placeholder {
  color: #999;
}

.login-btn {
  width: 100%;
  padding: 14px;
  border-radius: 25px;
  font-size: 16px;
  font-weight: 500;
  background: white;
  color: #667eea;
  margin-top: 20px;
  transition: all 0.3s;
}

.login-btn:hover:not(:disabled) {
  transform: scale(1.02);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
}

.login-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.login-footer {
  margin-top: 30px;
  color: white;
  font-size: 14px;
}

.login-footer a {
  margin-left: 8px;
  font-weight: 500;
}
</style>