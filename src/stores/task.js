import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { taskApi,uploadApi } from '@/api'

export const useTaskStore = defineStore('task', () => {
  const tasks = ref([])
  const taskStat = ref({});
  const listStats = ref({});
  const currentTask = ref(null)
  const loading = ref(false)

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

  // 上传文件
  async function uploadAttachment(task_id,file) {
    console.log('----上传文件----',file);
    return await taskApi.uploadAttachment({task_id:task_id,file})
  }

  // 删除文件
  async function deleteAttachment(params) {
    console.log('----删除文件----',params);
    return await taskApi.deleteAttachment(params)
  }

  // 获取任务列表
  function fetchTasks(params) {
    loading.value = true
    return taskApi.getList(params)
      .then(data => {
        tasks.value = data?.list || data || []
        return tasks.value
      })
      .catch(err => {
        console.error('获取需求列表失败:', err)
        return []
      })
      .finally(() => {
        loading.value = false
      })
  }

  // 获取列表统计指标
  function fetchListStats(params) {
    loading.value = true
    return taskApi.getListStats(params)
      .then(data => {
        listStats.value = data || {}
        return listStats.value
      })
      .catch(err => {
        console.error('获取任务列表指标失败:', err)
        return {}
      })
      .finally(() => {
        loading.value = false
      })
  }


  function fetchTasksMore(params) {
    loading.value = true
    return taskApi.getList(params)
      .then(data => {
        tasks.value = [...tasks.value, ...(data?.list || data || [])]
        return tasks.value
      })
      .catch(err => {
        console.error('获取需求列表失败:', err)
        return []
      })
      .finally(() => {
        loading.value = false
      })
  }

  // 获取任务详情
  function getTaskById(id) {
    return taskApi.getDetail(id)
    .then(data => {
      currentTask.value = data
      return data
    })
    .catch(err => {
      console.error('获取需求详情失败:', err)
      return null
    })
  }

  // 创建任务
  function createTask(taskData) {
    return taskApi.createTask(taskData)
      .then(res => {
        fetchTasks()
        return res
      })
  }

  function batchCreateTasks(params) {
    return taskApi.batchCreateTask(params)
      .then(res => {
        fetchTasks()
        return res
      })
  }

  async function updateTaskStatus(taskId, status, extraData = {}) {
    await taskApi.updateTaskStatus({status,status,id:taskId,...extraData}).then(
      res => {
        console.log('更新任务状态:', res)
      }
    );
    
    // 更新本地数据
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

  // 更新任务负责人
  async function updateTaskOwner(taskId, ownerId) {

    try {
      const result = await taskApi.updateTaskOwner({owner_id:ownerId,id:taskId})
      const task = mockTasks.find(t => t.id === taskId)
      if (task) {
        task.owner_id = ownerId
        task.status = 1 // 指派后变为待处理状态
      }
      return task
    } catch (error) {
      console.error('更新负责人失败:', error)
      return []
    } finally {

    }


    // const task = mockTasks.find(t => t.id === taskId)
    // if (task) {
    //   task.owner_id = ownerId
    //   task.status = 1 // 指派后变为待处理状态
    // }
    // return task
  }

  return {
    tasks,
    currentTask,
    taskStat,
    listStats,
    fetchTasks,
    getTaskById,
    createTask,
    batchCreateTasks,
    updateTaskStatus,
    getStatsByOwnerId,
    updateTaskOwner,
    uploadAttachment,
    deleteAttachment,
    fetchTasksMore,
    fetchListStats
  }
})