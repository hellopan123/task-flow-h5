<template>
  <div class="register-page">
    <div class="register-header">
      <button class="back-btn" @click="$router.push('/login')">←</button>
      <span>注册</span>
    </div>

    <div class="register-content">
      <div class="register-logo">
        <div class="logo-icon">✓</div>
      </div>

      <form @submit.prevent="handleRegister" class="register-form">
        <div class="form-item">
          <input
            v-model="registerForm.phone"
            type="text"
            placeholder="请输入手机号"
            class="form-input"
          />
        </div>

        <div class="form-item verify-code">
          <input
            v-model="registerForm.code"
            type="text"
            placeholder="请输入验证码"
            class="form-input"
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

        <div class="form-item">
          <input
            v-model="registerForm.password"
            type="password"
            placeholder="请设置密码"
            class="form-input"
          />
        </div>

        <div class="form-item">
          <input
            v-model="registerForm.confirmPassword"
            type="password"
            placeholder="请确认密码"
            class="form-input"
          />
        </div>

        <button type="submit" class="register-btn" :disabled="loading">
          {{ loading ? '注册中...' : '注 册' }}
        </button>
      </form>

      <div class="register-footer">
        <span>已有账号?</span>
        <a @click="$router.push('/login')">立即登录</a>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()

const registerForm = ref({
  phone: '',
  code: '',
  password: '',
  confirmPassword: ''
})

const loading = ref(false)
const countdown = ref(0)

const sendCode = () => {
  if (!registerForm.value.phone) {
    alert('请输入手机号')
    return
  }

  countdown.value = 60
  const timer = setInterval(() => {
    countdown.value--
    if (countdown.value <= 0) {
      clearInterval(timer)
    }
  }, 1000)

  alert('验证码已发送 (模拟)')
}

const handleRegister = async () => {
  const { phone, code, password, confirmPassword } = registerForm.value

  if (!phone || !code || !password || !confirmPassword) {
    alert('请填写完整信息')
    return
  }

  if (password !== confirmPassword) {
    alert('两次密码输入不一致')
    return
  }

  if (password.length < 6) {
    alert('密码长度至少6位')
    return
  }

  loading.value = true

  try {
    await new Promise(resolve => setTimeout(resolve, 500))
    userStore.register(phone, password, code)
    router.push('/home')
  } catch (error) {
    alert('注册失败，请重试')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.register-page {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  display: flex;
  flex-direction: column;
}

.register-header {
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 20px;
}

.back-btn {
  color: white;
  font-size: 24px;
}

.register-header span {
  color: white;
  font-size: 18px;
  font-weight: 500;
}

.register-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 20px;
}

.register-logo {
  margin-bottom: 40px;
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
}

.register-form {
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

.verify-code {
  display: flex;
  gap: 10px;
}

.verify-code .form-input {
  flex: 1;
}

.code-btn {
  padding: 0 16px;
  border-radius: 25px;
  background: rgba(255, 255, 255, 0.3);
  color: white;
  font-size: 13px;
  white-space: nowrap;
}

.code-btn:disabled {
  opacity: 0.7;
}

.register-btn {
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

.register-btn:hover:not(:disabled) {
  transform: scale(1.02);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
}

.register-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.register-footer {
  margin-top: 30px;
  color: white;
  font-size: 14px;
}

.register-footer a {
  margin-left: 8px;
  font-weight: 500;
}
</style>