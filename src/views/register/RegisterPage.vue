<template>
  <div class="register-page">
    <div class="bg-effect">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="register-container">
      <div class="register-header">
        <button class="back-btn" @click="$router.push('/login')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M19 12H5M12 19l-7-7 7-7"/>
          </svg>
        </button>
        <span class="header-title">注册</span>
        <span></span>
      </div>

      <div class="register-content">
        <div class="brand-section">
          <div class="brand-logo">
            <div class="logo-box">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                <path d="M5 12l5 5L20 7" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </div>
          </div>
          <h1 class="brand-title">创建账号</h1>
          <p class="brand-subtitle">开始使用 TaskFlow</p>
        </div>

        <form @submit.prevent="handleRegister" class="register-form">
          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.nickname, filled: registerForm.nickname }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/>
                  <circle cx="12" cy="7" r="4"/>
                </svg>
              </div>
              <input
                v-model="registerForm.nickname"
                type="text"
                placeholder="昵称"
                class="form-input"
                @focus="inputFocus.nickname = true"
                @blur="inputFocus.nickname = false"
              />
            </div>
          </div>

          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.phone, filled: registerForm.phone }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"/>
                </svg>
              </div>
              <input
                v-model="registerForm.phone"
                type="text"
                placeholder="手机号"
                class="form-input"
                @focus="inputFocus.phone = true"
                @blur="inputFocus.phone = false"
              />
            </div>
          </div>

          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.code, filled: registerForm.code }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
                  <path d="M7 11V7a5 5 0 0110 0v4"/>
                </svg>
              </div>
              <input
                v-model="registerForm.code"
                type="text"
                placeholder="验证码"
                class="form-input code-input"
                @focus="inputFocus.code = true"
                @blur="inputFocus.code = false"
              />
              <button
                type="button"
                class="code-btn"
                :disabled="countdown > 0"
                @click="sendCode"
              >
                {{ countdown > 0 ? `${countdown}s` : '获取验证码' }}
              </button>
            </div>
          </div>

          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.password, filled: registerForm.password }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/>
                </svg>
              </div>
              <input
                v-model="registerForm.password"
                type="password"
                placeholder="设置密码"
                class="form-input"
                @focus="inputFocus.password = true"
                @blur="inputFocus.password = false"
              />
            </div>
          </div>

          <div class="input-group">
            <div class="input-wrapper" :class="{ focus: inputFocus.confirmPassword, filled: registerForm.confirmPassword }">
              <div class="input-icon">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"/>
                </svg>
              </div>
              <input
                v-model="registerForm.confirmPassword"
                type="password"
                placeholder="确认密码"
                class="form-input"
                @focus="inputFocus.confirmPassword = true"
                @blur="inputFocus.confirmPassword = false"
              />
            </div>
          </div>

          <div class="terms">
            <label class="checkbox-label">
              <input type="checkbox" v-model="agreeTerms" />
              <span class="checkmark"></span>
              <span>我已阅读并同意 <a href="#">服务条款</a> 和 <a href="#">隐私政策</a></span>
            </label>
          </div>

          <button type="submit" class="register-btn" :disabled="loading || !agreeTerms">
            <span v-if="!loading">注 册</span>
            <div v-else class="spinner"></div>
          </button>
        </form>

        <div class="register-footer">
          <span>已有账号?</span>
          <a @click="$router.push('/login')">立即登录</a>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import {showToast} from 'vant'

const router = useRouter()
const userStore = useUserStore()

const registerForm = reactive({
  nickname: '',
  phone: '',
  code: '',
  password: '',
  confirmPassword: ''
})

const inputFocus = reactive({
  nickname: false,
  phone: false,
  code: false,
  password: false,
  confirmPassword: false
})

const loading = ref(false)
const countdown = ref(0)
const agreeTerms = ref(false)

const sendCode = async () => {
  if (!registerForm.phone) {
    showToast('请输入手机号')
    return
  }
  const phoneRegex = /^1[3-9]\d{9}$/
    if (!phoneRegex.test(registerForm.phone)) {
      showToast('请输入正确的手机号格式')
      return
    }

  try {
    await userStore.sendSmsCode(registerForm.phone, 'register')
    countdown.value = 60
    const timer = setInterval(() => {
      countdown.value--
      if (countdown.value <= 0) {
        clearInterval(timer)
      }
    }, 1000)
  } catch (error) {
    showToast(error.message || '发送验证码失败')
  }
}

const handleRegister = async () => {
  const { nickname, phone, code, password, confirmPassword } = registerForm

  if (!code) {
    showToast('请输入验证码')
    return
  }
  if (code.length !== 6) {
    showToast('请输入正确的验证码格式')
    return
  }

  if (password !== confirmPassword) {
    showToast('两次密码输入不一致')
    return
  }

  if (password.length < 6) {
    showToast('密码长度至少6位')
    return
  }

  if (!nickname || !phone || !code || !password || !confirmPassword) {
    showToast('请填写完整信息')
    return
  }

  loading.value = true

  try {
    await userStore.register(phone, password, code, nickname)
    router.push('/home')
  } catch (error) {
    showToast('注册失败，请重试')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.register-page {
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
  width: 350px;
  height: 350px;
  background: linear-gradient(135deg, rgba(167, 139, 250, 0.15), rgba(244, 114, 182, 0.12));
  top: -120px;
  left: -80px;
}

.blob-2 {
  width: 300px;
  height: 300px;
  background: linear-gradient(135deg, rgba(74, 222, 128, 0.12), rgba(56, 249, 215, 0.1));
  bottom: -80px;
  right: -80px;
}

.register-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  position: relative;
  z-index: 1;
}

.register-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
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
}

.back-btn svg {
  width: 20px;
  height: 20px;
}

.header-title {
  font-size: 18px;
  font-weight: 600;
  color: #1E293B;
}

.register-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 10px 24px 40px;
}

.brand-section {
  text-align: center;
  margin-bottom: 28px;
}

.brand-logo {
  margin-bottom: 14px;
}

.logo-box {
  width: 64px;
  height: 64px;
  margin: 0 auto;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 12px 32px rgba(102, 126, 234, 0.3);
}

.logo-box svg {
  width: 28px;
  height: 28px;
  stroke: white;
}

.brand-title {
  font-size: 26px;
  font-weight: 700;
  color: #1E293B;
  margin-bottom: 6px;
}

.brand-subtitle {
  font-size: 14px;
  color: #64748B;
}

.register-form {
  width: 100%;
  max-width: 360px;
}

.input-group {
  margin-bottom: 16px;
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
  padding: 14px 12px;
  font-size: 15px;
  background: transparent;
  color: #1E293B;
}

.form-input::placeholder {
  color: #94A3B8;
}

.code-input {
  /* max-width: 90px; */
}

.code-btn {
  padding: 6px 10px;
  font-size: 12px;
  color: #667EEA;
  background: rgba(102, 126, 234, 0.1);
  border-radius: 8px;
  white-space: nowrap;
  transition: all 0.3s;
  flex: 1;
}

.code-btn:hover:not(:disabled) {
  background: rgba(102, 126, 234, 0.2);
}

.code-btn:disabled {
  color: #94A3B8;
  background: #F1F5F9;
}

.terms {
  margin-bottom: 20px;
}

.checkbox-label {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  font-size: 12px;
  color: #64748B;
  cursor: pointer;
  line-height: 1.5;
}

.checkbox-label input {
  display: none;
}

.checkmark {
  width: 18px;
  height: 18px;
  border: 2px solid #E2E8F0;
  border-radius: 5px;
  position: relative;
  flex-shrink: 0;
  margin-top: 2px;
  transition: all 0.2s;
}

.checkbox-label input:checked + .checkmark {
  background: #667EEA;
  border-color: #667EEA;
}

.checkbox-label input:checked + .checkmark::after {
  content: '';
  position: absolute;
  left: 5px;
  top: 2px;
  width: 4px;
  height: 8px;
  border: solid white;
  border-width: 0 2px 2px 0;
  transform: rotate(45deg);
}

.checkbox-label a {
  color: #667EEA;
}

.register-btn {
  width: 100%;
  padding: 15px;
  border-radius: 16px;
  font-size: 15px;
  font-weight: 600;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  color: white;
  transition: all 0.3s;
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.35);
  display: flex;
  align-items: center;
  justify-content: center;
}

.register-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 12px 32px rgba(102, 126, 234, 0.45);
}

.register-btn:disabled {
  opacity: 0.6;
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

.register-footer {
  margin-top: 24px;
  color: #64748B;
  font-size: 15px;
}

.register-footer a {
  color: #667EEA;
  margin-left: 6px;
  font-weight: 600;
  cursor: pointer;
}
</style>