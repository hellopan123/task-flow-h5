<template>
  <div class="page-container">
    <div class="navbar">
      <button class="back-btn" @click="$router.back()">←</button>
      <span class="navbar-title">需求列表</span>
      <span class="add-btn">+ 新建</span>
    </div>

    <div class="filter-bar">
      <input v-model="searchKeyword" type="text" placeholder="搜索需求..." class="search-input" />
      <select v-model="filterStatus" class="filter-select">
        <option value="">全部状态</option>
        <option value="1">待处理</option>
        <option value="2">进行中</option>
        <option value="3">已完成</option>
        <option value="4">已关闭</option>
      </select>
    </div>

    <div class="requirement-list">
      <div
        v-for="req in requirements"
        :key="req.id"
        class="requirement-card"
        @click="$router.push(`/projects/${projectId}/requirements/${req.id}`)"
      >
        <div class="req-header">
          <span class="priority-tag" :class="`priority-${req.priority}`">
            {{ getPriorityText(req.priority) }}
          </span>
          <span class="req-name">{{ req.name }}</span>
        </div>
        <div class="req-code">需求编码: {{ req.code }}</div>
        <div class="req-meta">
          <span>任务: {{ req.task_count }}/{{ req.total }}</span>
          <div class="progress-bar">
            <div class="progress-fill" :style="{ width: req.progress + '%' }"></div>
          </div>
          <span class="status-tag" :class="`status-${req.status}`">
            {{ getStatusText(req.status) }}
          </span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()
const projectId = route.params.id

const searchKeyword = ref('')
const filterStatus = ref('')

const requirements = ref([
  { id: 1, name: '用户模块', code: 'REQ001', priority: 3, status: 2, task_count: 5, total: 10, progress: 50 },
  { id: 2, name: '商品模块', code: 'REQ002', priority: 2, status: 3, task_count: 3, total: 3, progress: 100 },
  { id: 3, name: '订单模块', code: 'REQ003', priority: 3, status: 1, task_count: 2, total: 8, progress: 25 },
  { id: 4, name: '支付模块', code: 'REQ004', priority: 4, status: 1, task_count: 0, total: 5, progress: 0 },
  { id: 5, name: '评论模块', code: 'REQ005', priority: 1, status: 4, task_count: 4, total: 4, progress: 100 }
])

const getPriorityText = (p) => ({ 1: '低', 2: '中', 3: '高', 4: '紧急' }[p] || '中')
const getStatusText = (s) => ({ 1: '待处理', 2: '进行中', 3: '已完成', 4: '已关闭' }[s] || '待处理')
</script>

<style scoped>
.page-container { min-height: 100vh; background: #f5f5f5; }

.navbar {
  background: white;
  padding: 50px 16px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.back-btn { font-size: 20px; }
.navbar-title { font-size: 18px; font-weight: 600; }
.add-btn { color: #1890ff; }

.filter-bar {
  display: flex;
  gap: 10px;
  padding: 12px 16px;
  background: white;
}

.search-input, .filter-select {
  padding: 8px 12px;
  border-radius: 6px;
  background: #f5f5f5;
  font-size: 13px;
}

.search-input { flex: 1; }

.requirement-list { padding: 12px 16px; }

.requirement-card {
  background: white;
  border-radius: 12px;
  padding: 14px;
  margin-bottom: 10px;
}

.req-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}

.priority-tag {
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 4px;
}

.priority-1 { background: #f0f0f0; color: #8c8c8c; }
.priority-2 { background: #e6f7ff; color: #1890ff; }
.priority-3 { background: #fffbe6; color: #faad14; }
.priority-4 { background: #fff1f0; color: #f5222d; }

.req-name { font-size: 15px; font-weight: 600; }
.req-code { font-size: 12px; color: #999; margin-bottom: 8px; }

.req-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 12px;
  color: #999;
}

.progress-bar {
  flex: 1;
  height: 4px;
  background: #f0f0f0;
  border-radius: 2px;
}

.progress-fill {
  height: 100%;
  background: #52c41a;
}

.status-tag {
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 11px;
}

.status-1 { background: #fffbe6; color: #faad14; }
.status-2 { background: #e6f7ff; color: #1890ff; }
.status-3 { background: #f6ffed; color: #52c41a; }
.status-4 { background: #f5f5f5; color: #999; }
</style>