<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">编辑资料</span>
      <span class="save-btn" @click="handleSave">保存</span>
    </div>

    <div class="form-content">
      <div class="avatar-section">
        <div class="avatar">👤</div>
        <span class="change-avatar">更换头像</span>
      </div>

      <div class="form-item">
        <label>昵称</label>
        <input v-model="form.nickname" placeholder="请输入昵称" />
      </div>

      <div class="form-item">
        <label>手机号</label>
        <input v-model="form.phone" placeholder="请输入手机号" />
      </div>

      <div class="form-item">
        <label>邮箱</label>
        <input v-model="form.email" placeholder="请输入邮箱" type="email" />
      </div>

      <div class="form-item">
        <label>职位</label>
        <input v-model="form.position" placeholder="请输入职位" />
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

const form = ref({
  nickname: userStore.userInfo?.nickname || '',
  phone: userStore.userInfo?.phone || '',
  email: userStore.userInfo?.email || '',
  position: userStore.userInfo?.position || ''
})

const handleSave = () => {
  userStore.setUserInfo({ ...userStore.userInfo, ...form.value })
  alert('保存成功')
  router.back()
}
</script>

<style scoped>
.page-container {
  min-height: 100vh;
  background: #f5f5f5;
}

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }
.save-btn { color: #1890ff; font-size: 15px; }

.form-content { padding: 16px; }

.avatar-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin-bottom: 30px;
}

.avatar {
  width: 80px;
  height: 80px;
  background: #f0f0f0;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 40px;
  margin-bottom: 10px;
}

.change-avatar { color: #1890ff; font-size: 14px; }

.form-item { margin-bottom: 16px; }
.form-item label { display: block; margin-bottom: 8px; font-size: 14px; color: #333; }
.form-item input {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  background: white;
}
</style>