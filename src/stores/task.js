import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { taskApi } from '@/api'

export const useTaskStore = defineStore('task', () => {
  const tasks = ref([])
  const taskStat = ref({});
  const currentTask = ref(null)

  // 模拟任务数据
  const mockTasks = [
    {
      id: 1,
      project_id: 1,
      requirement_id: 1,
      title: '完成用户登录功能',
      description: '实现手机号验证码登录和密码登录功能',
      owner_id: 2,
      creator_id: 1,
      status: 2,
      priority: 3,
      progress: 50,
      start_date: '2024-03-01',
      due_date: '2024-03-10',
      completed_time: null,
      create_time: '2024-03-01 10:00:00',
      requirement_name: '用户模块',
      owner_name: '李四'
    },
    {
      id: 2,
      project_id: 1,
      requirement_id: 1,
      title: '实现商品列表页',
      description: '开发商品列表展示、分页、筛选功能',
      owner_id: 3,
      creator_id: 1,
      status: 1,
      priority: 2,
      progress: 0,
      start_date: '2024-03-05',
      due_date: '2024-03-15',
      completed_time: null,
      create_time: '2024-03-05 10:00:00',
      requirement_name: '商品模块',
      owner_name: '王五'
    },
    {
      id: 3,
      project_id: 1,
      requirement_id: 2,
      title: '购物车功能开发',
      description: '实现加入购物车、数量修改、删除功能',
      owner_id: 2,
      creator_id: 1,
      status: 3,
      priority: 3,
      progress: 100,
      start_date: '2024-02-20',
      due_date: '2024-02-28',
      completed_time: '2024-02-27 18:00:00',
      create_time: '2024-02-20 10:00:00',
      requirement_name: '购物车模块',
      owner_name: '李四'
    },
    {
      id: 4,
      project_id: 2,
      requirement_id: 3,
      title: 'APP启动页设计',
      description: '设计APP启动页和引导页',
      owner_id: 4,
      creator_id: 1,
      status: 4,
      priority: 2,
      progress: 100,
      start_date: '2024-02-01',
      due_date: '2024-02-10',
      completed_time: '2024-02-08 17:00:00',
      create_time: '2024-02-01 10:00:00',
      requirement_name: 'UI设计',
      owner_name: '赵六'
    },
    {
      id: 5,
      project_id: 1,
      requirement_id: 1,
      title: '用户个人中心开发',
      description: '开发个人资料编辑、订单查看等功能',
      owner_id: null,
      creator_id: 1,
      status: 1,
      priority: 1,
      progress: 0,
      start_date: null,
      due_date: '2024-03-20',
      completed_time: null,
      create_time: '2024-03-10 10:00:00',
      requirement_name: '用户模块',
      owner_name: null
    }
  ]

  // 统计数据
  const taskStats = computed(() => {
    const list = tasks.value.length ? tasks.value : mockTasks
    return {
      pending: list.filter(t => t.status === 1).length,
      inProgress: list.filter(t => t.status === 2).length,
      completed: list.filter(t => t.status === 3).length,
      closed: list.filter(t => t.status === 4).length,
      total: list.length
    }
  })

  function fetchTasks(filters = {}) {
    let result = [...mockTasks]

    if (filters.type === 'published') {
      result = result.filter(t => t.creator_id === 1)
    } else if (filters.type === 'assigned') {
      result = result.filter(t => t.owner_id === 1)
    }

    if (filters.status) {
      result = result.filter(t => t.status === filters.status)
    }

    if (filters.priority) {
      result = result.filter(t => t.priority === filters.priority)
    }

    if (filters.search) {
      result = result.filter(t => t.title.includes(filters.search))
    }

    tasks.value = result
    return result
  }

  function getTaskById(id) {
    currentTask.value = mockTasks.find(t => t.id === Number(id))
    return currentTask.value
  }

  function createTask(taskData) {
    const newTask = {
      id: Date.now(),
      ...taskData,
      status: taskData.owner_id ? 1 : 0,
      progress: 0,
      create_time: new Date().toISOString()
    }
    mockTasks.push(newTask)
    return newTask
  }

  function batchCreateTasks(taskList, requirementId) {
    const createdTasks = taskList.map(taskData => ({
      id: Date.now() + Math.random(),
      project_id: taskData.project_id,
      requirement_id: requirementId,
      title: taskData.title,
      description: taskData.description || '',
      owner_id: null,
      creator_id: 1,
      status: 0,
      priority: taskData.priority || 2,
      progress: 0,
      start_date: null,
      due_date: taskData.due_date || null,
      completed_time: null,
      create_time: new Date().toISOString(),
      requirement_name: '',
      owner_name: null
    }))
    mockTasks.push(...createdTasks)
    return createdTasks
  }

  function updateTaskStatus(taskId, status, extraData = {}) {
    const task = mockTasks.find(t => t.id === taskId)
    if (task) {
      task.status = status
      if (status === 3) {
        task.completed_time = new Date().toISOString()
        task.progress = 100
      }
      Object.assign(task, extraData)
    }
    return task
  }

  async function getStatsByOwnerId(owner_id) {

    try {
      const result = await taskApi.getStatsByOwnerId(owner_id)
      taskStat.value = result || {}
      return taskStat.value
    } catch (error) {
      console.error('获取任务统计失败:', error)
      taskStat.value = []
      return []
    } finally {

    }
  }
  return {
    tasks,
    currentTask,
    taskStats,
    fetchTasks,
    getTaskById,
    createTask,
    batchCreateTasks,
    updateTaskStatus,
    getStatsByOwnerId
  }
})