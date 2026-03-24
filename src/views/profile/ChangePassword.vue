<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">修改密码</span>
    </div>

    <div class="form-content">
      <div class="form-item">
        <label>当前密码</label>
        <input v-model="form.oldPassword" type="password" placeholder="请输入当前密码" />
      </div>

      <div class="form-item">
        <label>新密码</label>
        <input v-model="form.newPassword" type="password" placeholder="请输入新密码" />
      </div>

      <div class="form-item">
        <label>确认新密码</label>
        <input v-model="form.confirmPassword" type="password" placeholder="请再次输入新密码" />
      </div>

      <button class="submit-btn" @click="handleSubmit">确认修改</button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()

const form = ref({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const handleSubmit = () => {
  if (!form.value.oldPassword || !form.value.newPassword) {
    alert('请填写完整信息')
    return
  }
  if (form.value.newPassword !== form.value.confirmPassword) {
    alert('两次密码输入不一致')
    return
  }
  alert('密码修改成功')
  router.back()
}
</script>

<style scoped>
.page-container { min-height: 100vh; background: #f5f5f5; }

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  align-items: center;
}

.back-btn { font-size: 20px; }
.navbar-title { margin-left: 20px; font-size: 18px; font-weight: 600; }

.form-content { padding: 16px; }

.form-item { margin-bottom: 16px; }
.form-item label { display: block; margin-bottom: 8px; font-size: 14px; }
.form-item input {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  background: white;
}

.submit-btn {
  width: 100%;
  padding: 14px;
  background: #1890ff;
  color: white;
  border-radius: 8px;
  font-size: 16px;
  margin-top: 20px;
}
</style>