import { defineStore } from 'pinia'
import { ref } from 'vue'
import { request } from '@/utils/request'
import { requirementApi } from '@/api'

export const useRequirementStore = defineStore('requirement', () => {
  const requirements = ref([])
  const requirementList = ref([])
  const loading = ref(false)
  const currentRequirement = ref(null)

  function fetchRequirementsByProject(projectId,params) {
    loading.value = true
    console.log(params);
    return request.get('/requirement/by_project', { project_id: projectId, page: 1, limit: 100 ,...params})
      .then(data => {
        requirements.value = data?.list || data || []
        return requirements.value
      })
      .catch(err => {
        console.error('获取需求列表失败:', err)
        return []
      })
      .finally(() => {
        loading.value = false
      })
  }

  function fetchRequirements(params={}) {
    loading.value = true
    console.log(params);
    return requirementApi.getList({ page: 1, limit: 100 ,...params})
      .then(data => {
        requirementList.value = data?.list || data || []
        return requirementList.value
      })
      .catch(err => {
        console.error('获取需求列表失败:', err)
        return []
      })
      .finally(() => {
        loading.value = false
      })
  }

  function createRequirement(data) {
    return request.post('/requirement/create', data)
      .then(res => {
        fetchRequirementsByProject(data.project_id,{})
        return res
      })
  }

  function updateRequirement(data) {
    return request.post('/requirement/update', data)
  }

  function deleteRequirement(id, projectId) {
    return request.post('/requirement/delete', { id })
      .then(() => {
        fetchRequirementsByProject(projectId,{})
      })
  }
  function getRequirementById(id) {
    return request.get('/requirement/detail', { id })
      .then(data => {
        currentRequirement.value = data
        return data
      })
      .catch(err => {
        console.error('获取需求详情失败:', err)
        return null
      })
  }

  return {
    requirements,
    loading,
    fetchRequirementsByProject,
    fetchRequirements,
    createRequirement,
    updateRequirement,
    deleteRequirement,
    getRequirementById
  }
})