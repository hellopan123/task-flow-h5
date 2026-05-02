<template>
  <div class="landing-page">
    <div class="bg-decoration">
      <div class="shape shape-1"></div>
      <div class="shape shape-2"></div>
      <div class="shape shape-3"></div>
    </div>

    <div class="landing-content">
      <div class="hero-section">
        <div class="logo-container">
          <div class="logo-mark">
            <div class="logo-inner">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                <path d="M5 12l5 5L20 7" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </div>
          </div>
        </div>
        <h1 class="title">TaskFlow</h1>
        <p class="tagline">智能任务协作平台</p>
        <p class="description">让团队协作更高效，让任务管理更简单</p>
      </div>

      <div class="features">
        <div class="feature-card" v-for="(feature, index) in features" :key="index" :style="{ '--delay': index * 0.1 + 's' }">
          <div class="feature-icon" :style="{ background: feature.gradient }">
            <span v-html="feature.icon"></span>
          </div>
          <div class="feature-text">
            <h3>{{ feature.title }}</h3>
            <p>{{ feature.desc }}</p>
          </div>
        </div>
      </div>

      <div class="actions">
        <button class="btn-primary" @click="$router.push('/login')">
          <span>立即开始</span>
          <svg class="arrow-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
            <path d="M5 12h14M12 5l7 7-7 7" stroke-linecap="round" stroke-linejoin="round"/>
          </svg>
        </button>
        <button class="btn-secondary" @click="$router.push('/register')">注册账号</button>
      </div>
    </div>

    <div class="landing-footer">
      <div class="footer-line"></div>
      <p>© 2024 TaskFlow. All rights reserved.</p>
    </div>
  </div>
</template>

<script setup>
const features = [
  {
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M3 7V17C3 18.1046 3.89543 19 5 19H19C20.1046 19 21 18.1046 21 17V9C21 7.89543 20.1046 7 19 7H13L11 5H5C3.89543 5 3 5.89543 3 7Z"/></svg>',
    title: '项目管理',
    desc: '全面的项目生命周期管理',
    gradient: 'linear-gradient(135deg, #667EEA 0%, #764BA2 100%)'
  },
  {
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5M9 5C9 3.89543 9.89543 3 11 3H13C14.1046 3 15 3.89543 15 5"/><path d="M9 14L11 16L15 12"/></svg>',
    title: '需求管理',
    desc: '需求文档化，跟踪进度',
    gradient: 'linear-gradient(135deg, #F093FB 0%, #F5576C 100%)'
  },
  {
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M9 11L12 14L22 4"/><path d="M21 12V19C21 20.1046 20.1046 21 19 21H5C3.89543 21 3 20.1046 3 19V5C3 3.89543 3.89543 3 5 3H16"/></svg>',
    title: '任务协作',
    desc: '可视化任务看板与分配',
    gradient: 'linear-gradient(135deg, #4FACFE 0%, #00F2FE 100%)'
  },
  {
    icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M17 21V19C17 16.7909 15.2091 15 13 15H5C2.79086 15 1 16.7909 1 19V21"/><circle cx="9" cy="7" r="4"/><path d="M23 21V19C23 17.1362 21.7252 15.5701 20 15.126"/><path d="M16 3.126C17.7252 3.57006 19 5.13623 19 7"/></svg>',
    title: '团队协作',
    desc: '实时同步团队进展',
    gradient: 'linear-gradient(135deg, #43E97B 0%, #38F9D7 100%)'
  }
]
</script>

<style scoped>
.landing-page {
  height: 100vh;
  height: 100dvh;
  display: flex;
  flex-direction: column;
  background: linear-gradient(135deg, #F8FAFC 0%, #E2E8F0 100%);
  color: #1E293B;
  position: relative;
  overflow: hidden;
}

.bg-decoration {
  position: absolute;
  inset: 0;
  overflow: hidden;
  pointer-events: none;
}

.shape {
  position: absolute;
  border-radius: 50%;
  opacity: 0.6;
}

.shape-1 {
  width: 240px;
  height: 240px;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.15), rgba(118, 75, 162, 0.15));
  top: -60px;
  right: -40px;
  filter: blur(35px);
}

.shape-2 {
  width: 200px;
  height: 200px;
  background: linear-gradient(135deg, rgba(79, 172, 254, 0.15), rgba(0, 242, 254, 0.15));
  bottom: -30px;
  left: -30px;
  filter: blur(30px);
}

.shape-3 {
  width: 140px;
  height: 140px;
  background: linear-gradient(135deg, rgba(67, 233, 123, 0.12), rgba(56, 249, 215, 0.12));
  top: 30%;
  left: 10%;
  filter: blur(25px);
}

.landing-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px 24px;
  position: relative;
  z-index: 1;
  overflow-y: auto;
}

.hero-section {
  text-align: center;
  margin-bottom: 32px;
}

.logo-container {
  margin-bottom: 16px;
}

.logo-mark {
  width: 70px;
  height: 70px;
  margin: 0 auto;
  position: relative;
}

.logo-mark::before {
  content: '';
  position: absolute;
  inset: -6px;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.3), rgba(79, 172, 254, 0.3));
  border-radius: 24px;
  filter: blur(12px);
  z-index: -1;
  animation: glow 3s ease-in-out infinite;
}

@keyframes glow {
  0%, 100% { opacity: 0.6; transform: scale(1); }
  50% { opacity: 0.8; transform: scale(1.05); }
}

.logo-inner {
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 16px 32px rgba(102, 126, 234, 0.3);
}

.logo-inner svg {
  width: 28px;
  height: 28px;
  stroke: white;
}

.title {
  font-size: 36px;
  font-weight: 800;
  letter-spacing: -0.03em;
  background: linear-gradient(135deg, #1E293B 0%, #475569 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  margin-bottom: 6px;
}

.tagline {
  font-size: 14px;
  background: linear-gradient(135deg, #667EEA, #F5576C);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  font-weight: 600;
  margin-bottom: 8px;
  letter-spacing: 0.15em;
  text-transform: uppercase;
}

.description {
  font-size: 13px;
  color: #64748B;
  max-width: 260px;
}

.features {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
  margin-bottom: 32px;
  width: 100%;
  max-width: 340px;
}

.feature-card {
  background: white;
  border-radius: 14px;
  padding: 14px;
  display: flex;
  align-items: flex-start;
  gap: 12px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04), 0 1px 3px rgba(0, 0, 0, 0.06);
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  animation: fadeInUp 0.5s ease-out forwards;
  animation-delay: var(--delay);
  opacity: 0;
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(16px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.feature-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.08), 0 4px 12px rgba(0, 0, 0, 0.04);
}

.feature-icon {
  width: 40px;
  height: 40px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.feature-icon span{
  height: 20px;
}

.feature-icon :deep(svg) {
  width: 20px;
  height: 20px;
  stroke: white;
}

.feature-text h3 {
  font-size: 14px;
  font-weight: 600;
  margin-bottom: 2px;
  color: #1E293B;
}

.feature-text p {
  font-size: 11px;
  color: #94A3B8;
  line-height: 1.4;
}

.actions {
  display: flex;
  flex-direction: column;
  gap: 12px;
  width: 100%;
  max-width: 260px;
}

.btn-primary, .btn-secondary {
  padding: 14px 28px;
  border-radius: 14px;
  font-size: 14px;
  font-weight: 600;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.btn-primary {
  background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  color: white;
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.35);
}

.btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 32px rgba(102, 126, 234, 0.45);
}

.arrow-icon {
  width: 16px;
  height: 16px;
  transition: transform 0.3s;
}

.btn-primary:hover .arrow-icon {
  transform: translateX(4px);
}

.btn-secondary {
  background: white;
  border: 2px solid #E2E8F0;
  color: #475569;
}

.btn-secondary:hover {
  border-color: #667EEA;
  color: #667EEA;
  background: #F8FAFC;
}

.landing-footer {
  padding: 16px;
  text-align: center;
  position: relative;
  z-index: 1;
}

.footer-line {
  width: 50px;
  height: 1px;
  background: linear-gradient(90deg, transparent, rgba(0,0,0,0.1), transparent);
  margin: 0 auto 12px;
}

.landing-footer p {
  font-size: 11px;
  color: #94A3B8;
}
</style>