import { defineStore } from 'pinia'
import { ref } from 'vue'
import { request } from '@/utils/request'

export const useProjectStore = defineStore('project', () => {
  const projects = ref([])
  const currentProject = ref(null)
  const loading = ref(false)

  function fetchProjects(params = {}) {
    loading.value = true
    return request.get('/project/list', { page: 1, limit: 100, ...params })
      .then(data => {
        projects.value = data?.list || data || []
        return projects.value
      })
      .catch(err => {
        console.error('获取项目列表失败:', err)
        projects.value = []
        return []
      })
      .finally(() => {
        loading.value = false
      })
  }

  function getProjectById(id) {
    return request.get('/project/detail', { id })
      .then(data => {
        currentProject.value = data
        return data
      })
      .catch(err => {
        console.error('获取项目详情失败:', err)
        return null
      })
  }

  function createProject(projectData) {
    return request.post('/project/create', {
      project_name: projectData.project_name,
      project_code: projectData.project_code || '',
      description: projectData.description || '',
      start_date: projectData.start_date || '',
      end_date: projectData.end_date || ''
    })
      .then(data => {
        // 创建成功后刷新列表
        fetchProjects()
        return data
      })
  }

  function updateProject(projectData) {
    return request.post('/project/update', projectData)
      .then(() => {
        // 更新成功后刷新列表
        fetchProjects()
      })
  }

  function deleteProject(id) {
    return request.post('/project/delete', { id })
      .then(() => {
        // 删除成功后刷新列表
        fetchProjects()
      })
  }

  function fetchProjectRequirements(projectId) {
    return request.get('/requirement/by_project', { project_id: projectId, page: 1, limit: 100 })
      .then(data => {
        return data?.list || data || []
      })
      .catch(err => {
        console.error('获取需求列表失败:', err)
        return []
      })
  }

  return {
    projects,
    currentProject,
    loading,
    fetchProjects,
    getProjectById,
    createProject,
    updateProject,
    deleteProject,
    fetchProjectRequirements
  }
})