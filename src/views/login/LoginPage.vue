<template>
  <div class="login-page">
    <div class="bg-effect">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="login-container">
      <div class="login-header">
        <button class="back-btn" @click="$router.push('/')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M19 12H5M12 19l-7-7 7-7"/>
          </svg>
        </button>
      </div>

      <div class="login-content">
        <div class="brand-section">
          <div class="brand-logo">
            <div class="logo-box">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                <path d="M5 12l5 5L20 7" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </div>
          </div>
          <h1 class="brand-title">欢迎回来</h1>
          <p class="brand-subtitle">登录您的 TaskFlow 账号</p>
        </div>

        <form @submit.prevent="handleLogin" class="login-form">
          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.phone, filled: loginForm.phone }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/>
                </svg>
              </div>
              <input
                v-model="loginForm.phone"
                type="text"
                placeholder="手机号"
                class="form-input"
                @focus="inputFocus.phone = true"
                @blur="inputFocus.phone = false"
              />
            </div>
          </div>

          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.password, filled: loginForm.password }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/>
                </svg>
              </div>
              <input
                v-model="loginForm.password"
                type="password"
                placeholder="密码"
                class="form-input"
                @focus="inputFocus.password = true"
                @blur="inputFocus.password = false"
              />
            </div>
          </div>

          <div class="form-options">
            <label class="checkbox-label">
              <input type="checkbox" v-model="rememberMe" />
              <span class="checkmark"></span>
              <span>记住我</span>
            </label>
            <a href="#" class="forgot-link">忘记密码?</a>
          </div>

          <button type="submit" class="login-btn" :disabled="loading">
            <span v-if="!loading">登 录</span>
            <div v-else class="spinner"></div>
          </button>
        </form>

        <div class="login-footer">
          <span>还没有账号?</span>
          <a @click="$router.push('/register')">立即注册</a>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const loginForm = reactive({
  phone: '',
  password: ''
})

const inputFocus = reactive({
  phone: false,
  password: false
})

const rememberMe = ref(false)
const loading = ref(false)

const handleLogin = async () => {
  if (!loginForm.phone || !loginForm.password) {
    alert('请输入手机号和密码')
    return
  }

  loading.value = true

  try {
    await userStore.login(loginForm.phone, loginForm.password)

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
  background: linear-gradient(135deg, #F8FAFC 0%, #E2E8F0 100%);
  display: flex;
  flex-direction: column;
  position: relative;
  overflow: hidden;
}

.bg-effect {
  position: absolute;
  inset: 0;
  overflow: hidden;
  pointer-events: none;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
}

.blob-1 {
  width: 400px;
  height: 400px;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.2), rgba(118, 75, 162, 0.15));
  top: -150px;
  right: -100px;
}

.blob-2 {
  width: 350px;
  height: 350px;
  background: linear-gradient(135deg, rgba(79, 172, 254, 0.15), rgba(0, 242, 254, 0.1));
  bottom: -100px;
  left: -100px;
}

.login-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  position: relative;
  z-index: 1;
}

.login-header {
  padding: 20px 16px;
}

.back-btn {
  width: 44px;
  height: 44px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 14px;
  background: white;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06);
  color: #475569;
  transition: all 0.3s;
}

.back-btn:hover {
  transform: scale(1.05);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
}

.back-btn svg {
  width: 20px;
  height: 20px;
}

.login-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 20px 24px 40px;
}

.brand-section {
  text-align: center;
  margin-bottom: 36px;
}

.brand-logo {
  margin-bottom: 20px;
}

.logo-box {
  width: 72px;
  height: 72px;
  margin: 0 auto;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  border-radius: 22px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 16px 40px rgba(102, 126, 234, 0.3);
}

.logo-box svg {
  width: 32px;
  height: 32px;
  stroke: white;
}

.brand-title {
  font-size: 28px;
  font-weight: 700;
  color: #1E293B;
  margin-bottom: 8px;
}

.brand-subtitle {
  font-size: 15px;
  color: #64748B;
}

.login-form {
  width: 100%;
  max-width: 340px;
}

.input-group {
  margin-bottom: 18px;
}

.input-wrapper {
  display: flex;
  align-items: center;
  background: white;
  border: 2px solid #F1F5F9;
  border-radius: 16px;
  padding: 0 16px;
  transition: all 0.3s;
}

.input-wrapper.focus {
  border-color: #667EEA;
  box-shadow: 0 0 0 4px rgba(102, 126, 234, 0.1);
}

.input-wrapper.filled {
  border-color: #10B981;
}

.input-icon {
  width: 20px;
  height: 20px;
  color: #94A3B8;
  flex-shrink: 0;
}

.input-icon svg {
  width: 100%;
  height: 100%;
}

.input-wrapper.focus .input-icon {
  color: #667EEA;
}

.form-input {
  flex: 1;
  padding: 16px 12px;
  font-size: 15px;
  background: transparent;
  color: #1E293B;
}

.form-input::placeholder {
  color: #94A3B8;
}

.form-options {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.checkbox-label {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 14px;
  color: #64748B;
  cursor: pointer;
}

.checkbox-label input {
  display: none;
}

.checkmark {
  width: 20px;
  height: 20px;
  border: 2px solid #E2E8F0;
  border-radius: 6px;
  position: relative;
  transition: all 0.2s;
}

.checkbox-label input:checked + .checkmark {
  background: #667EEA;
  border-color: #667EEA;
}

.checkbox-label input:checked + .checkmark::after {
  content: '';
  position: absolute;
  left: 6px;
  top: 2px;
  width: 5px;
  height: 10px;
  border: solid white;
  border-width: 0 2.5px 2.5px 0;
  transform: rotate(45deg);
}

.forgot-link {
  font-size: 14px;
  color: #667EEA;
  font-weight: 500;
}

.login-btn {
  width: 100%;
  padding: 16px;
  border-radius: 16px;
  font-size: 16px;
  font-weight: 600;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  color: white;
  transition: all 0.3s;
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.35);
  display: flex;
  align-items: center;
  justify-content: center;
}

.login-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 12px 32px rgba(102, 126, 234, 0.45);
}

.login-btn:disabled {
  opacity: 0.8;
}

.spinner {
  width: 22px;
  height: 22px;
  border: 3px solid rgba(255, 255, 255, 0.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.login-footer {
  margin-top: 28px;
  color: #64748B;
  font-size: 15px;
}

.login-footer a {
  color: #667EEA;
  margin-left: 6px;
  font-weight: 600;
  cursor: pointer;
}
</style>