<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <div class="navbar">
      <button class="back-btn" @click="$router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">修改密码</span>
      <div class="placeholder"></div>
    </div>

    <div class="form-content">
      <div class="security-tips">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
        </svg>
        <span>为保护您的账户安全，请定期更换密码</span>
      </div>

      <div class="form-card">
        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
              <path d="M7 11V7a5 5 0 0110 0v4"/>
            </svg>
            当前密码
          </label>
          <div class="input-wrapper" :class="{ focus: focusField === 'old', error: errors.oldPassword }">
            <input
              v-model="form.oldPassword"
              :type="showPassword.old ? 'text' : 'password'"
              placeholder="请输入当前密码"
              @focus="focusField = 'old'; clearError('oldPassword')"
              @blur="focusField = ''"
            />
            <button class="toggle-password" @click="showPassword.old = !showPassword.old" type="button">
              <svg v-if="showPassword.old" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24"/>
                <line x1="1" y1="1" x2="23" y2="23"/>
              </svg>
              <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                <circle cx="12" cy="12" r="3"/>
              </svg>
            </button>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
              <path d="M7 11V7a5 5 0 0110 0v4"/>
            </svg>
            新密码
          </label>
          <div class="input-wrapper" :class="{ focus: focusField === 'new', error: errors.newPassword }">
            <input
              v-model="form.newPassword"
              :type="showPassword.new ? 'text' : 'password'"
              placeholder="请输入新密码"
              @focus="focusField = 'new'; clearError('newPassword')"
              @blur="focusField = ''"
            />
            <button class="toggle-password" @click="showPassword.new = !showPassword.new" type="button">
              <svg v-if="showPassword.new" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24"/>
                <line x1="1" y1="1" x2="23" y2="23"/>
              </svg>
              <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                <circle cx="12" cy="12" r="3"/>
              </svg>
            </button>
          </div>
        </div>

        <div class="form-item">
          <label>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
              <path d="M9 12l2 2 4-4"/>
            </svg>
            确认新密码
          </label>
          <div class="input-wrapper" :class="{ focus: focusField === 'confirm', error: errors.confirmPassword }">
            <input
              v-model="form.confirmPassword"
              :type="showPassword.confirm ? 'text' : 'password'"
              placeholder="请再次输入新密码"
              @focus="focusField = 'confirm'; clearError('confirmPassword')"
              @blur="focusField = ''"
            />
            <button class="toggle-password" @click="showPassword.confirm = !showPassword.confirm" type="button">
              <svg v-if="showPassword.confirm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24"/>
                <line x1="1" y1="1" x2="23" y2="23"/>
              </svg>
              <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                <circle cx="12" cy="12" r="3"/>
              </svg>
            </button>
          </div>
        </div>
      </div>

      <button class="submit-btn" @click="handleSubmit">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
        </svg>
        确认修改
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { authApi } from '@/api/auth'

const router = useRouter()

const focusField = ref('')

const form = ref({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// 错误状态
const errors = ref({
  oldPassword: false,
  newPassword: false,
  confirmPassword: false
})

// 密码显示/隐藏状态
const showPassword = ref({
  old: false,
  new: false,
  confirm: false
})

const submitting = ref(false)

// 清除错误
const clearError = (field) => {
  errors.value[field] = false
}

const handleSubmit = async () => {
  // 重置错误状态
  errors.value.oldPassword = !form.value.oldPassword
  errors.value.newPassword = !form.value.newPassword
  errors.value.confirmPassword = !form.value.confirmPassword

  // 验证必填
  if (!form.value.oldPassword) {
    showToast('请输入当前密码')
    return
  }
  if (!form.value.newPassword) {
    showToast('请输入新密码')
    return
  }
  if (!form.value.confirmPassword) {
    showToast('请再次输入新密码')
    return
  }

  // 验证新密码长度
  if (form.value.newPassword.length < 6) {
    errors.value.newPassword = true
    showToast('密码长度不能少于6位')
    return
  }

  // 验证两次密码一致
  if (form.value.newPassword !== form.value.confirmPassword) {
    errors.value.confirmPassword = true
    showToast('两次密码输入不一致')
    return
  }

  if (submitting.value) return
  submitting.value = true

  try {
    await authApi.changePassword({
      oldPassword: form.value.oldPassword,
      newPassword: form.value.newPassword
    })
    showToast('密码修改成功')
    router.back()
  } catch (error) {
    console.log('修改密码失败:', error)
    showToast(error.message || '修改密码失败')
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f8fafc;
  position: relative;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 240px;
  pointer-events: none;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.4;
}

.blob-1 {
  width: 180px;
  height: 180px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  top: -30px;
  right: -30px;
}

.blob-2 {
  width: 120px;
  height: 120px;
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  top: 80px;
  left: -30px;
}

.navbar {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 50px 16px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 10px;
  color: white;
}

.back-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.placeholder {
  width: 36px;
}

.form-content {
  position: relative;
  z-index: 10;
  padding: 20px 16px;
}

.security-tips {
  display: flex;
  align-items: center;
  gap: 10px;
  background: rgba(102, 126, 234, 0.1);
  padding: 14px 16px;
  border-radius: 12px;
  margin-bottom: 20px;
}

.security-tips svg {
  width: 20px;
  height: 20px;
  color: #667eea;
  flex-shrink: 0;
}

.security-tips span {
  font-size: 13px;
  color: #667eea;
}

.form-card {
  background: white;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.form-item {
  margin-bottom: 20px;
}

.form-item:last-child {
  margin-bottom: 0;
}

.form-item label {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 10px;
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.form-item label svg {
  width: 16px;
  height: 16px;
  color: #667eea;
}

.input-wrapper {
  position: relative;
}

.input-wrapper input {
  width: 100%;
  padding: 14px 40px 14px 16px;
  border: 1px solid #e8e8e8;
  border-radius: 12px;
  font-size: 14px;
  background: #fafafa;
  transition: all 0.3s;
}

.toggle-password {
  position: absolute;
  right: 12px;
  top: 50%;
  transform: translateY(-50%);
  background: none;
  border: none;
  padding: 4px;
  cursor: pointer;
  color: #999;
  display: flex;
  align-items: center;
  justify-content: center;
}

.toggle-password svg {
  width: 20px;
  height: 20px;
}

.toggle-password:hover {
  color: #666;
}

.input-wrapper input:focus {
  border-color: #667eea;
  outline: none;
  background: white;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.input-wrapper.error input {
  border-color: #ee4444;
  background: #fff5f5;
}

.input-wrapper.error input:focus {
  box-shadow: 0 0 0 3px rgba(238, 68, 68, 0.1);
}

.submit-btn {
  width: 100%;
  padding: 16px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border-radius: 14px;
  font-size: 16px;
  font-weight: 600;
  margin-top: 24px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
  border: none;
  cursor: pointer;
  transition: all 0.3s;
}

.submit-btn:active {
  transform: scale(0.98);
}

.submit-btn svg {
  width: 20px;
  height: 20px;
}
</style>