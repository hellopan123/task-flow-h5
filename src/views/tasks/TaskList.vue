<template>
  <div class="page-container" @click="closeDropdowns">
    <!-- 背景装饰 -->
    <div class="bg-decoration">
      <div class="blob blob-1"></div>
      <div class="blob blob-2"></div>
    </div>

    <!-- 顶部导航 -->
    <div class="navbar">
      <button class="back-btn" @click="$router.push('/home')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M19 12H5M12 19l-7-7 7-7"/>
        </svg>
      </button>
      <span class="navbar-title">任务列表</span>
      <span class="add-btn" @click="showCreateMenu = true">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 5v14M5 12h14"/>
        </svg>
      </span>
    </div>

    <!-- Tab切换 -->
    <div class="tab-switch">
      <div
        v-for="tab in tabs"
        :key="tab.value"
        class="tab-item"
        :class="{ active: currentTab === tab.value }"
        @click="changeTab(tab.value)"
      >
        <span class="tab-text">{{ tab.label }}</span>
        <div class="tab-indicator" v-if="currentTab === tab.value"></div>
      </div>
    </div>

    <!-- 筛选 -->
    <div class="filter-bar" @click.stop>
      <!-- 状态下拉 -->
      <div class="filter-select-wrapper">
        <div class="filter-select" :class="{ active: statusDropdownOpen }" @click="statusDropdownOpen = !statusDropdownOpen; priorityDropdownOpen = false">
          <span>{{ statusText }}</span>
          <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M6 9l6 6 6-6"/>
          </svg>
        </div>
        <div class="dropdown-panel" v-if="statusDropdownOpen">
          <div class="dropdown-item" 
          v-for="stats in statusList"
          :key="stats.value"
          :class="{ selected: filterStatus === stats.value }" @click="changeStatus(stats.value)">{{ stats.label }}</div>
        </div>
      </div>

      <!-- 优先级下拉 -->
      <div class="filter-select-wrapper">
        <div class="filter-select" :class="{ active: priorityDropdownOpen }" @click="priorityDropdownOpen = !priorityDropdownOpen; statusDropdownOpen = false">
          <span>{{ priorityText }}</span>
          <svg class="select-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M6 9l6 6 6-6"/>
          </svg>
        </div>
        <div class="dropdown-panel" v-if="priorityDropdownOpen">
          <div class="dropdown-item" 
          v-for="priority in priorityList"
          :key="priority.value"
          :class="{ selected: priority.value === filterPriority }" @click="changePriority(priority.value)">{{ priority.label }}</div>
        </div>
      </div>

      <div class="search-box" :class="{ focus: searchFocus }">
        <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="11" cy="11" r="8"/>
          <path d="M21 21l-4.35-4.35"/>
        </svg>
        <input
          v-model="searchKeyword"
          type="text"
          placeholder="搜索任务..."
          class="search-input"
          @focus="searchFocus = true; closeDropdowns()"
          @blur="searchFocus = false"
          @input="searchHandle()"
        />
      </div>
    </div>

    <!-- 任务统计 -->
    <div class="task-stats">
      <div class="stat-item" v-for="stat in listStats" :key="stat.status" :style="{ '--accent': stat.color }">
        <span class="stat-value">{{ stat.count }}</span>
        <span class="stat-label">{{ stat.label }}</span>
      </div>
    </div>

    <!-- 任务列表 -->
    <div class="task-list">
      <div
        v-for="task in tasks"
        :key="task.id"
        class="task-card"
        @click="$router.push(`/tasks/${task.id}`)"
      >
        <div class="task-card-header">
          <div class="task-priority" :class="`priority-${task.priority}`">
            <span class="priority-dot"></span>
            {{ getPriorityText(task.priority) }}
          </div>
          <div class="task-status" :class="`status-${task.status}`">
            {{ getStatusText(task.status) }}
          </div>
        </div>
        <h3 class="task-title">{{ task.title }}</h3>
        <div class="task-requirement">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
            <path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5"/>
          </svg>
          <span>{{ task.requirement_info.requirement_name }}</span>
        </div>
        <div class="task-card-footer">
          <div class="task-owner" :class="{ unassigned: !task.owner_info.nickname }">
            <div class="owner-avatar">
              {{ task.owner_info.nickname ? task.owner_info.nickname.charAt(0) : '?' }}
            </div>
            <span>{{ task.owner_info.nickname || '待指派' }}</span>
          </div>
          <div class="task-due" v-if="task.due_date">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
              <rect x="3" y="4" width="18" height="18" rx="2" ry="2"/>
              <line x1="16" y1="2" x2="16" y2="6"/>
              <line x1="8" y1="2" x2="8" y2="6"/>
              <line x1="3" y1="10" x2="21" y2="10"/>
            </svg>
            <span>{{ task.due_date }}</span>
          </div>
        </div>
      </div>

      <!-- 空状态 -->
      <div class="empty-state" v-if="tasks.length === 0">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1">
          <path d="M9 5H7C5.89543 5 5 5.89543 5 7V19C5 20.1046 5.89543 21 7 21H17C18.1046 21 19 20.1046 19 19V7C19 5.89543 18.1046 5 17 5H15M9 5C9 6.10457 9.89543 7 11 7H13C14.1046 7 15 6.10457 15 5M9 5C9 3.89543 9.89543 3 11 3H13C14.1046 3 15 3.89543 15 5"/>
        </svg>
        <p>暂无任务</p>
      </div>

      <!-- 加载中提示 -->
      <div class="loading-tip" v-if="loading">
        <span>加载中...</span>
      </div>
      <!-- 没有更多提示 -->
      <div class="no-more-tip" v-if="!hasMore && tasks.length > 0">
        <span>没有更多了</span>
      </div>
    </div>

    <!-- 创建任务 -->
    <div class="action-sheet" v-if="showCreateMenu" @click="showCreateMenu = false">
      <div class="action-content" @click.stop>
        <div class="action-header">创建任务</div>
        <div class="action-item" @click="$router.push('/tasks/create'); showCreateMenu = false">
          <div class="action-icon create">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
          </div>
          <div class="action-text">
            <span class="action-title">创建单个任务</span>
            <span class="action-desc">为单个需求创建任务</span>
          </div>
          <svg class="action-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M9 18l6-6-6-6"/>
          </svg>
        </div>
        <div class="action-item" @click="$router.push('/tasks/batch-create'); showCreateMenu = false">
          <div class="action-icon batch">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/>
              <polyline points="14,2 14,8 20,8"/>
              <line x1="16" y1="13" x2="8" y2="13"/>
              <line x1="16" y1="17" x2="8" y2="17"/>
              <polyline points="10,9 9,9 8,9"/>
            </svg>
          </div>
          <div class="action-text">
            <span class="action-title">批量创建任务</span>
            <span class="action-desc">通过Excel导入批量创建</span>
          </div>
          <svg class="action-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M9 18l6-6-6-6"/>
          </svg>
        </div>
        <div class="action-cancel" @click="showCreateMenu = false">取消</div>
      </div>
    </div>

    <!-- 底部导航 -->
    <TabBar />
  </div>
</template>

<script setup>
import { ref, computed, onMounted ,onUnmounted} from 'vue'
import { useRoute } from 'vue-router'
import { useTaskStore } from '@/stores/task'
import TabBar from '@/components/TabBar.vue'
import {showLoadingToast,closeToast} from 'vant'

const route = useRoute()
const taskStore = useTaskStore()

const tabs = [
  { label: '全部', value: 'all' },
  { label: '我发布的', value: '1' },
  { label: '指派给我', value: '2' }
]

//
const statusList = [
  {label: '全部', value: ''},
  {label: '待处理', value: '1'},
  {label: '进行中', value: '2'},
  {label: '已完成', value: '3'},
  {label: '已关闭', value: '4'},
];

//1-低 2-中 3-高 4-紧急
const priorityList = [
  {label: '全部', value: ''},
  {label: '紧急', value: '4'},
  {label: '高', value: '3'},
  {label: '中', value: '2'},
  {label: '低', value: '1'},
];

// 统计数据
const stats = computed(() => [
  { status: 1, label: '待处理', count: 0, color: '#faad14' },
  { status: 2, label: '进行中', count: 0, color: '#1890ff' },
  { status: 3, label: '已完成', count: 0, color: '#52c41a' },
  { status: 4, label: '已关闭', count: 0, color: '#999' }
])

const currentTab = ref(route.query.type || 'all')
const filterStatus = ref('')
const filterPriority = ref('')
const searchKeyword = ref('')
const tasks = computed(() => taskStore.tasks)
const listStats = computed(() => {
  const statsInfo = taskStore.listStats;
  return [
    { status: 1, label: '待处理', count: statsInfo.pending || 0, color: '#faad14' },
    { status: 2, label: '进行中', count: statsInfo.in_progress || 0, color: '#1890ff' },
    { status: 3, label: '已完成', count: statsInfo.completed || 0, color: '#52c41a' },
    { status: 4, label: '已关闭', count: statsInfo.closed || 0, color: '#999' }
  ];
})
const searchFocus = ref(false)
const showCreateMenu = ref(false)
const statusDropdownOpen = ref(false)
const priorityDropdownOpen = ref(false)

const page = ref(1);
const limit = ref(20);
const loading = ref(false);
const hasMore = ref(true);


const statusText = computed(() => {
  const map = { '': '全部状态', '1': '待处理', '2': '进行中', '3': '已完成', '4': '已关闭' }
  return map[filterStatus.value] || '全部状态'
})

const priorityText = computed(() => {
  const map = { '': '全部优先级', '1': '低', '2': '中', '3': '高', '4': '紧急' }
  return map[filterPriority.value] || '全部优先级'
})


const getPriorityText = (priority) => {
  const map = { 1: '低', 2: '中', 3: '高', 4: '紧急' }
  return map[priority] || '中'
}

const getStatusText = (status) => {
  const map = { 0: '未指派', 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }
  return map[status] || '待处理'
}
const closeDropdowns = () => {
  statusDropdownOpen.value = false
  priorityDropdownOpen.value = false
}

const fetchListStats = async () => {
  showLoadingToast();
  await taskStore.fetchListStats({ 
    type: currentTab.value, 
    status: filterStatus.value, 
    priority:filterPriority.value, 
    title:searchKeyword.value
  })
  closeToast();
}

// 获取任务列表
const filteredTasks = async () => {
  showLoadingToast();
  await taskStore.fetchTasks({ 
    page: 1, 
    limit: limit.value, 
    type: currentTab.value, 
    status: filterStatus.value, 
    priority:filterPriority.value, 
    title:searchKeyword.value
  })
  closeToast();
}

const loadMore = async() => {
  if(!hasMore.value || loading.value){
    return;
  }
  loading.value = true;
  const nextPage = page.value + 1;
  try{
    const res = await taskStore.fetchTasksMore({ 
      page: nextPage, 
      limit: limit.value, 
      type: currentTab.value, 
      status: filterStatus.value, 
      priority:filterPriority.value, 
      title:searchKeyword.value
    })
    if (res && res.length > 0) {
      page.value = nextPage
      if (res.length < limit.value) {
        hasMore.value = false
      }
    } else {
      hasMore.value = false
    }
    closeToast();
  }catch(e){

  }finally{
  loading.value = false;
  }
}

// 切换tab
const changeTab = (tab)=>{
  currentTab.value = tab;
  page.value = 1;
  hasMore.value = true;
  filteredTasks();
  fetchListStats();
}

// 滚动检测处理加载更多
const handleScroll = () =>{
  const top = window.scrollY || document.documentElement.scrollTop;
  const windowHeight = window.innerHeight || document.documentElement.clientHeight;
  const height = document.documentElement.scrollHeight;
  if(top + windowHeight >= height - 100){
    loadMore();
  }
}

// 改变状态
const changeStatus = (status) =>{
  filterStatus.value = status;
  statusDropdownOpen.value = false;
  filteredTasks();
  fetchListStats();
}

// 改变优先级
const changePriority = (priority) =>{
  filterPriority.value = priority;
  priorityDropdownOpen.value = false;
  filteredTasks();
  fetchListStats();
}
// 防抖函数
const debounce = (fn, delay = 300) => {
  let timer = null
  return (...args) => {
    if (timer) clearTimeout(timer)
    timer = setTimeout(() => fn(...args), delay)
  }
}
// 搜索操作
const searchHandle = debounce(() => {
   filteredTasks();
   fetchListStats();
},500);

// 初始化获取任务列表
onMounted(() => {
  filteredTasks();
  fetchListStats();
  // 监听滚动事件
  window.addEventListener('scroll', handleScroll);
})
// 组件卸载时移除滚动事件监听
onUnmounted(()=>{
  // 移除滚动事件监听
  window.removeEventListener('scroll', handleScroll)
});

</script>

<style scoped>
.page-container {
  min-height: calc(100vh - 72px);
  background: #f8fafc;
  padding-bottom: 80px;
  position: relative;
  overflow: hidden;
}

.bg-decoration {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 280px;
  pointer-events: none;
  z-index: 0;
}

.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.6;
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
  top: 100px;
  left: -50px;
}

.navbar {
  position: relative;
  z-index: 10;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 16px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn, .add-btn {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 10px;
  color: white;
}

.back-btn svg, .add-btn svg {
  width: 20px;
  height: 20px;
}

.navbar-title {
  font-size: 18px;
  font-weight: 600;
  color: white;
}

.tab-switch {
  position: relative;
  z-index: 10;
  display: flex;
  background: white;
  padding: 0 16px;
  margin: 0 16px;
  border-radius: 12px;
  margin-top: -10px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
}

.tab-item {
  flex: 1;
  padding: 14px 16px;
  font-size: 14px;
  color: #666;
  cursor: pointer;
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
}

.tab-item.active {
  color: #667eea;
  font-weight: 500;
}

.tab-text {
  position: relative;
  z-index: 1;
}

.tab-indicator {
  position: absolute;
  bottom: 0;
  width: 40px;
  height: 3px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 3px 3px 0 0;
}

.filter-bar {
  position: relative;
  z-index: 11;
  display: flex;
  gap: 10px;
  padding: 16px;
  background: transparent;
  flex-wrap: wrap;
}

.filter-select-wrapper {
  position: relative;
}

.filter-select {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  border-radius: 10px;
  background: white;
  font-size: 13px;
  border: 1px solid #e8e8e8;
  color: #333;
  cursor: pointer;
  min-width: 100px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
  transition: all 0.2s;
}

.filter-select.active, .filter-select:active {
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.15);
}

.select-arrow {
  width: 14px;
  height: 14px;
  color: #999;
  transition: transform 0.2s;
}

.filter-select.active .select-arrow {
  transform: rotate(180deg);
  color: #667eea;
}

.dropdown-panel {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  right: 0;
  background: white;
  border-radius: 12px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
  /* z-index: 200; */
  overflow: hidden;
  animation: dropdownIn 0.2s ease;
}

@keyframes dropdownIn {
  from {
    opacity: 0;
    transform: translateY(-8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.dropdown-item {
  padding: 12px 14px;
  font-size: 13px;
  color: #333;
  transition: all 0.15s;
}

.dropdown-item:active {
  background: #f5f5f5;
}

.dropdown-item.selected {
  color: #667eea;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
  font-weight: 500;
}

.search-box {
  flex: 1;
  min-width: 120px;
  display: flex;
  align-items: center;
  background: white;
  border-radius: 10px;
  padding: 0 14px;
  border: 1px solid #e8e8e8;
  transition: all 0.3s;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
}

.search-box.focus {
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

.search-icon {
  width: 18px;
  height: 18px;
  color: #999;
}

.search-input {
  flex: 1;
  padding: 10px 0;
  border: none;
  background: transparent;
  font-size: 13px;
  outline: none;
}

.task-stats {
  position: relative;
  z-index: 10;
  display: flex;
  gap: 12px;
  padding: 0 16px 16px;
}

.stat-item {
  flex: 1;
  background: white;
  border-radius: 12px;
  padding: 14px 10px;
  text-align: center;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
  border-left: 3px solid var(--accent);
}

.stat-value {
  display: block;
  font-size: 22px;
  font-weight: 700;
  color: var(--accent);
}

.stat-label {
  font-size: 12px;
  color: #999;
  margin-top: 2px;
}

.task-list {
  position: relative;
  z-index: 10;
  padding: 0 16px;
}

.task-card {
  background: white;
  border-radius: 16px;
  padding: 16px;
  margin-bottom: 12px;
  box-shadow: 0 2px 16px rgba(0, 0, 0, 0.04);
  transition: all 0.3s;
}

.task-card:active {
  transform: scale(0.98);
}

.task-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.task-priority {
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

.task-status {
  font-size: 11px;
  padding: 4px 10px;
  border-radius: 20px;
  font-weight: 500;
}

.status-0 { background: #fffbe6; color: #faad14; }
.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }

.task-title {
  font-size: 15px;
  font-weight: 600;
  color: #333;
  margin: 0 0 10px;
  line-height: 1.4;
}

.task-requirement {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 13px;
  color: #666;
  margin-bottom: 14px;
}

.task-requirement svg {
  width: 14px;
  height: 14px;
  color: #999;
}

.task-card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 12px;
  border-top: 1px solid #f0f0f0;
}

.task-owner {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #666;
}

.owner-avatar {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 600;
}

.task-owner.unassigned {
  color: #faad14;
}

.task-owner.unassigned .owner-avatar {
  background: linear-gradient(135deg, #faad14 0%, #ffc53d 100%);
}

.task-due {
  display: flex;
  align-items: center;
  gap: 5px;
  font-size: 12px;
  color: #999;
}

.task-due svg {
  width: 14px;
  height: 14px;
}

.empty-state {
  text-align: center;
  padding: 60px 0;
  color: #999;
}

.empty-state svg {
  width: 60px;
  height: 60px;
  margin-bottom: 16px;
  opacity: 0.3;
}

.action-sheet {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1000;
  display: flex;
  align-items: flex-end;
  animation: fadeIn 0.2s ease;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.action-content {
  width: 100%;
  background: white;
  border-radius: 20px 20px 0 0;
  animation: slideUp 0.3s ease;
}

@keyframes slideUp {
  from { transform: translateY(100%); }
  to { transform: translateY(0); }
}

.action-header {
  text-align: center;
  padding: 16px;
  font-size: 16px;
  font-weight: 600;
  color: #333;
  border-bottom: 1px solid #f0f0f0;
}

.action-item {
  display: flex;
  align-items: center;
  padding: 16px 20px;
  border-bottom: 1px solid #f5f5f5;
}

.action-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 14px;
}

.action-icon.create {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.action-icon.batch {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  color: white;
}

.action-icon svg {
  width: 22px;
  height: 22px;
}

.action-text {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.action-title {
  font-size: 15px;
  font-weight: 500;
  color: #333;
}

.action-desc {
  font-size: 12px;
  color: #999;
  margin-top: 2px;
}

.action-arrow {
  width: 18px;
  height: 18px;
  color: #ccc;
}

.action-cancel {
  padding: 18px;
  text-align: center;
  color: #999;
  font-size: 15px;
}
</style>