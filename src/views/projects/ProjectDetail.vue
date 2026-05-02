<template>
  <div class="page-container">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">项目详情</span>
      <button class="more-btn">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="1"/>
          <circle cx="19" cy="12" r="1"/>
          <circle cx="5" cy="12" r="1"/>
        </svg>
      </button>
    </div>

    <!-- 项目头部 -->
    <div class="project-header" v-if="loading">
      <van-loading type="spinner" size="24px" style="text-align: center; padding: 40px;">加载中...</van-loading>
    </div>
    <div class="project-header" v-else-if="project">
      <div class="project-badges">
        <div class="project-status" :class="`status-${project.status}`">
          {{ getStatusText(project.status) }}
        </div>
      </div>
      <h1 class="project-name">{{ project.project_name }}</h1>
      <p class="project-desc">{{ project.description || '暂无项目描述' }}</p>

      <div class="project-stats">
        <div class="stat-item">
          <span class="stat-value">{{ project.start_date }}</span>
          <span class="stat-label">开始时间</span>
        </div>
        <div class="stat-divider"></div>
        <div class="stat-item">
          <span class="stat-value">{{ project.end_date }}</span>
          <span class="stat-label">结束时间</span>
        </div>
        <div class="stat-divider"></div>
        <div class="stat-item">
          <span class="stat-value">{{ requirements.length }}</span>
          <span class="stat-label">需求数</span>
        </div>
      </div>

      <div class="progress-section">
        <div class="progress-header">
          <span>项目进度</span>
          <span class="progress-value">{{ project.progress }}%</span>
        </div>
        <div class="progress-bar">
          <div class="progress-fill" :style="{ width: project.progress + '%' }"></div>
        </div>
      </div>
    </div>

    <!-- 项目成员 -->
    <div class="section">
      <div class="section-header">
        <div class="section-title">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/>
            <circle cx="9" cy="7" r="4"/>
            <path d="M23 21v-2a4 4 0 00-3-3.87"/>
            <path d="M16 3.13a4 4 0 010 7.75"/>
          </svg>
          项目成员
          <span class="count">{{ members.length || 0 }}</span>
        </div>
        <button class="add-btn" @click="handleAddMember">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M12 5v14M5 12h14"/>
          </svg>
          添加
        </button>
      </div>
      <div class="member-list">
        <div class="member-item" v-for="(member, index) in members" :key="index">
          <div class="member-avatar" :style="{ background: getAvatarGradient(index) }">
            {{ member.name?.charAt(0) || '?' }}
          </div>
          <div class="member-info">
            <span class="member-name">{{ member.name || '未知' }}</span>
            <span class="member-role">{{ member.role || '未设置职位' }}</span>
          </div>
        </div>
      </div>
    </div>

    <!-- 需求列表 -->
    <div class="section">
      <div class="section-header">
        <div class="section-title">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5"/>
          </svg>
          需求列表
          <span class="count">{{ requirements.length }}</span>
        </div>
        <button class="add-btn" @click="$router.push(`/projects/${id}/requirements`)">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M12 5v14M5 12h14"/>
          </svg>
          新建
        </button>
      </div>
      <div class="requirement-list">
        <div
          class="requirement-card"
          v-for="req in requirements"
          :key="req.id"
          @click="$router.push(`/projects/${id}/requirements/${req.id}`)"
        >
          <div class="req-card-header">
            <div class="req-priority" :class="`priority-${req.priority}`">
              <span class="priority-dot"></span>
              {{ getPriorityText(req.priority) }}
            </div>
            <div class="req-status" :class="getReqStatusClass(req)">
              {{ getReqStatus(req) }}
            </div>
          </div>
          <h3 class="req-name">{{ req.requirement_name }}</h3>
          <div class="req-progress">
            <div class="progress-info">
              <span>任务进度</span>
              <span class="progress-text">{{ req.completed_task_count }}/{{ req.task_count }}</span>
            </div>
            <div class="progress-bar">
              <div class="progress-fill" :style="{ width: req.completed_task_count / req.task_count * 100 + '%' }"></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 添加成员弹窗 -->
    <van-popup
      v-model:show="showMemberPopup"
      position="bottom"
      round
      closeable
    >
      <div class="popup-header">
        <span>添加项目成员</span>
      </div>
      <div class="member-select-list">
        <div v-if="availableMembers.length === 0" class="empty-tip">
          暂无可添加的成员
        </div>
        <div
          v-for="member in availableMembers"
          :key="member.id"
          class="member-select-item"
          :class="{ selected: selectedMembers.includes(member.id) }"
          @click="toggleMember(member.id)"
        >
          <div class="member-avatar" :style="{ background: getAvatarGradient(member.id) }">
            {{ member.nickname?.charAt(0) }}
          </div>
          <div class="member-info">
            <span class="member-name">{{ member.nickname }}</span>
            <span class="member-role">{{ member.position || '未设置职位' }}</span>
          </div>
          <van-icon v-if="selectedMembers.includes(member.id)" name="success" color="#667eea" />
        </div>
      </div>
      <div class="popup-footer">
        <button class="btn-cancel" @click="showMemberPopup = false">取消</button>
        <button
          class="btn-confirm"
          :disabled="selectedMembers.length === 0 || adding"
          @click="confirmAddMember"
        >
          {{ adding ? '添加中...' : `添加 (${selectedMembers.length})` }}
        </button>
      </div>
    </van-popup>

    <!-- 底部导航 -->
    <TabBar />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useProjectStore } from '@/stores/project'
import { request } from '@/utils/request'
import { showToast, showLoadingToast, closeToast, showSuccessToast, showFailToast } from 'vant'
import TabBar from '@/components/TabBar.vue'

const route = useRoute()
const projectStore = useProjectStore()
const id = route.params.id
const availableMembers = ref([]);
const selectedMembers = ref([]);
const showMemberPopup = ref(false);
const adding = ref(false);

const project = ref(null)
const loading = ref(true)

const members = ref([
  { name: '张三', role: '项目经理' },
  { name: '李四', role: '开发工程师' },
  { name: '王五', role: 'UI设计师' },
  { name: '赵六', role: '测试工程师' },
  { name: '钱七', role: '产品经理' }
])

const requirements = ref([])

const gradients = [
  'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
  'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)',
  'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)',
  'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)',
  'linear-gradient(135deg, #fa709a 0%, #fee140 100%)'
]

const getAvatarGradient = (index) => gradients[index % gradients.length]

const getStatusText = (status) => {
  const map = { 1: '未开始', 2: '进行中', 3: '已完成', 4: '已暂停' }
  return map[status] || '进行中'
}

const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const getReqStatus = (req) => {
  if (req.progress === 100) return '已完成'
  if (req.task_count > 0) return '进行中'
  return '待开始'
}

const getReqStatusClass = (req) => {
  if (req.progress === 100) return 'completed'
  if (req.task_count > 0) return 'in-progress'
  return 'pending'
}

// 添加项目成员
const handleAddMember = async () => {
  try {
    const data = await request.get('/project/available_members', { id })
    availableMembers.value = data || []
    // 排除已存在的成员
    const existingIds = project.value?.members?.map(m => m.user_id) || []
    availableMembers.value = availableMembers.value.filter(m => !existingIds.includes(m.id))
    selectedMembers.value = []
    showMemberPopup.value = true
  } catch (err) {
    showToast(err.message || '获取成员列表失败')
  }
}

// 切换成员选中状态
const toggleMember = (memberId) => {
  const index = selectedMembers.value.indexOf(memberId)
  if (index > -1) {
    selectedMembers.value.splice(index, 1)
  } else {
    selectedMembers.value.push(memberId)
  }
}

// 确认添加成员
const confirmAddMember = async () => {
  if (selectedMembers.value.length === 0) return

  adding.value = true
  try {
    await request.post('/project/add_members', {
      id,
      member_ids: selectedMembers.value
    })
    showSuccessToast('添加成功')
    showMemberPopup.value = false
    // 刷新项目详情
    project.value = await projectStore.getProjectById(id)
    // 更新成员列表
    if (project.value?.members) {
      members.value = project.value.members.map(m => ({
        name: m.user_info?.nickname || '',
        role: m.user_info?.position || '',
        user_id: m.user_id
      }))
    }
  } catch (err) {
    showFailToast(err.message || '添加失败')
  } finally {
    adding.value = false
  }
}

onMounted(async () => {
  loading.value = true
  try {
    const [projectData, requirementsData] = await Promise.all([
      projectStore.getProjectById(id),
      projectStore.fetchProjectRequirements(id)
    ])
    project.value = projectData
    requirements.value = requirementsData
    // 从 project 中获取成员列表
    if (projectData?.members) {
      members.value = projectData.members.map(m => ({
        name: m.user_info?.nickname || '',
        role: m.user_info?.position || '',
        user_id: m.user_id
      }))
    }
  } catch (err) {
    showToast(err.message || '获取项目详情失败')
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.page-container {
  min-height: calc(100vh - 72px);
  background: #f8fafc;
  padding-bottom: 80px;
  position: relative;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 360px;
  pointer-events: none;
  z-index: 0;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.5;
}

.blob-1 {
  width: 200px;
  height: 200px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  top: -50px;
  right: -50px;
}

.blob-2 {
  width: 150px;
  height: 150px;
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  top: 150px;
  left: -50px;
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

.back-btn, .more-btn {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 10px;
  color: white;
}

.back-btn svg, .more-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.project-header {
  position: relative;
  z-index: 10;
  background: white;
  margin: 16px;
  border-radius: 20px;
  padding: 24px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.project-badges {
  display: flex;
  gap: 10px;
  margin-bottom: 14px;
}

.project-status {
  font-size: 12px;
  padding: 6px 14px;
  border-radius: 20px;
  font-weight: 500;
}

.status-1 { background: #f5f5f5; color: #999; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #fff1f0; color: #f5222d; }

.project-name {
  font-size: 22px;
  font-weight: 700;
  color: #333;
  margin: 0 0 10px;
}

.project-desc {
  font-size: 14px;
  color: #666;
  line-height: 1.6;
  margin: 0 0 20px;
}

.project-stats {
  display: flex;
  align-items: center;
  justify-content: space-around;
  padding: 16px 0;
  border-top: 1px solid #f0f0f0;
  border-bottom: 1px solid #f0f0f0;
  margin-bottom: 20px;
}

.stat-item {
  text-align: center;
}

.stat-value {
  display: block;
  font-size: 16px;
  font-weight: 700;
  color: #667eea;
}

.stat-label {
  font-size: 12px;
  color: #999;
}

.stat-divider {
  width: 1px;
  height: 30px;
  background: #f0f0f0;
}

.progress-section {
  margin-top: 8px;
}

.progress-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
  font-size: 14px;
  color: #666;
}

.progress-value {
  font-size: 18px;
  font-weight: 700;
  color: #667eea;
}

.progress-bar {
  height: 8px;
  background: #f0f0f0;
  border-radius: 4px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
  border-radius: 4px;
  transition: width 0.3s;
}

.section {
  position: relative;
  z-index: 10;
  background: white;
  margin: 0 16px 16px;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  color: #333;
}

.section-title svg {
  width: 18px;
  height: 18px;
  color: #667eea;
}

.count {
  font-size: 12px;
  background: #667eea;
  color: white;
  padding: 2px 10px;
  border-radius: 20px;
}

.add-btn {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #667eea;
  font-size: 14px;
  font-weight: 500;
  background: none;
  border: none;
  cursor: pointer;
}

.add-btn svg {
  width: 16px;
  height: 16px;
}

.member-list {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 12px;
}

.member-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.member-avatar {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 16px;
  font-weight: 600;
}

.member-info {
  text-align: center;
}

.member-name {
  display: block;
  font-size: 12px;
  font-weight: 500;
  color: #333;
  text-align: left;
}

.member-role {
  font-size: 10px;
  color: #999;
  display: block;
  text-align: left;
}

.requirement-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.requirement-card {
  padding: 16px;
  background: #fafafa;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.3s;
}

.requirement-card:active {
  background: #f0f0f0;
}

.req-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.req-priority {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 500;
}

.priority-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.priority-1 { color: #8c8c8c; }
.priority-1 .priority-dot { background: #8c8c8c; }
.priority-2 { color: #1890ff; }
.priority-2 .priority-dot { background: #1890ff; }
.priority-3 { color: #faad14; }
.priority-3 .priority-dot { background: #faad14; }
.priority-4 { color: #f5222d; }
.priority-4 .priority-dot { background: #f5222d; }

.req-status {
  font-size: 11px;
  padding: 4px 12px;
  border-radius: 20px;
  font-weight: 500;
}

.req-status.pending { background: #fffbe6; color: #faad14; }
.req-status.in-progress { background: #e6f7ff; color: #1890ff; }
.req-status.completed { background: #f6ffed; color: #52c41a; }

.req-name {
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin: 0 0 12px;
}

.req-progress {
  padding-top: 12px;
  border-top: 1px solid #f0f0f0;
}

.progress-info {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: #999;
  margin-bottom: 8px;
}

.progress-text {
  color: #667eea;
  font-weight: 600;
}

.progress-bar {
  height: 4px;
  background: #e8e8e8;
  border-radius: 2px;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
  border-radius: 2px;
}

/* 添加成员弹窗样式 */
.popup-header {
  padding: 16px 20px;
  font-size: 16px;
  font-weight: 600;
  border-bottom: 1px solid #f0f0f0;
  text-align: center;
}

.member-select-list {
  max-height: 60vh;
  overflow-y: auto;
  padding: 12px;
}

.empty-tip {
  text-align: center;
  padding: 40px 20px;
  color: #999;
}

.member-select-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  border-radius: 12px;
  margin-bottom: 8px;
  cursor: pointer;
  transition: all 0.2s;
}

.member-select-item:active {
  background: #f5f5f5;
}

.member-select-item.selected {
  background: #f0f5ff;
}

.member-select-item .member-avatar {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 14px;
  font-weight: 600;
  flex-shrink: 0;
}

.member-select-item .member-info {
  flex: 1;
  min-width: 0;
}

.member-select-item .member-name {
  display: block;
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.member-select-item .member-role {
  font-size: 12px;
  color: #999;
}

.popup-footer {
  display: flex;
  gap: 12px;
  padding: 16px 20px 24px;
}

.popup-footer .btn-cancel,
.popup-footer .btn-confirm {
  flex: 1;
  padding: 12px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 600;
}

.popup-footer .btn-cancel {
  background: #f5f5f5;
  color: #666;
}

.popup-footer .btn-confirm {
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: white;
}

.popup-footer .btn-confirm:disabled {
  background: #c4c4c4;
  cursor: not-allowed;
}
</style>