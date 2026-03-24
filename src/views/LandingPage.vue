<template>
  <div class="landing-page">
    <div class="landing-content">
      <div class="logo">
        <div class="logo-icon">✓</div>
        <h1>任务协作管理系统</h1>
      </div>
      <p class="subtitle">高效的项目管理与团队协作平台</p>

      <div class="features">
        <div class="feature">
          <span class="feature-icon">📁</span>
          <span>项目管理</span>
        </div>
        <div class="feature">
          <span class="feature-icon">📋</span>
          <span>需求管理</span>
        </div>
        <div class="feature">
          <span class="feature-icon">✅</span>
          <span>任务协作</span>
        </div>
        <div class="feature">
          <span class="feature-icon">👥</span>
          <span>团队管理</span>
        </div>
      </div>

      <div class="actions">
        <button class="btn-primary" @click="$router.push('/login')">立即登录</button>
        <button class="btn-secondary" @click="$router.push('/register')">注册账号</button>
      </div>
    </div>

    <div class="landing-footer">
      <p>© 2024 任务协作管理系统</p>
    </div>
  </div>
</template>

<script setup>
</script>

<style scoped>
.landing-page {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.landing-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px 20px;
  text-align: center;
}

.logo {
  margin-bottom: 20px;
}

.logo-icon {
  width: 80px;
  height: 80px;
  background: white;
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 40px;
  color: #667eea;
  margin: 0 auto 20px;
}

.logo h1 {
  font-size: 28px;
  font-weight: 600;
}

.subtitle {
  font-size: 16px;
  opacity: 0.9;
  margin-bottom: 60px;
}

.features {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 20px;
  margin-bottom: 60px;
  width: 100%;
  max-width: 320px;
}

.feature {
  background: rgba(255, 255, 255, 0.15);
  border-radius: 12px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.feature-icon {
  font-size: 28px;
}

.feature span:last-child {
  font-size: 14px;
}

.actions {
  display: flex;
  flex-direction: column;
  gap: 12px;
  width: 100%;
  max-width: 280px;
}

.btn-primary, .btn-secondary {
  padding: 14px 32px;
  border-radius: 25px;
  font-size: 16px;
  font-weight: 500;
  transition: all 0.3s;
}

.btn-primary {
  background: white;
  color: #667eea;
}

.btn-primary:hover {
  transform: scale(1.02);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
}

.btn-secondary {
  background: transparent;
  border: 2px solid white;
  color: white;
}

.btn-secondary:hover {
  background: rgba(255, 255, 255, 0.15);
}

.landing-footer {
  padding: 20px;
  text-align: center;
  font-size: 12px;
  opacity: 0.7;
}
</style>