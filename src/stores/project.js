import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useProjectStore = defineStore('project', () => {
  const projects = ref([])
  const currentProject = ref(null)

  // 模拟项目数据
  const mockProjects = [
    {
      id: 1,
      project_name: '电商平台重构',
      project_code: 'PRJ001',
      description: '对现有电商平台进行技术重构，提升性能',
      owner_id: 1,
      start_date: '2024-01-01',
      end_date: '2024-06-30',
      status: 2,
      progress: 60,
      creator_id: 1,
      create_time: '2024-01-01 10:00:00',
      member_count: 5,
      requirement_count: 10
    },
    {
      id: 2,
      project_name: '移动端APP开发',
      project_code: 'PRJ002',
      description: '开发iOS和Android移动端应用',
      owner_id: 1,
      start_date: '2024-02-01',
      end_date: '2024-12-31',
      status: 2,
      progress: 30,
      creator_id: 1,
      create_time: '2024-02-01 10:00:00',
      member_count: 8,
      requirement_count: 15
    },
    {
      id: 3,
      project_name: '数据分析后台',
      project_code: 'PRJ003',
      description: '构建企业数据分析和可视化后台',
      owner_id: 2,
      start_date: '2024-03-01',
      end_date: '2024-09-30',
      status: 1,
      progress: 0,
      creator_id: 1,
      create_time: '2024-03-01 10:00:00',
      member_count: 3,
      requirement_count: 5
    }
  ]

  function fetchProjects() {
    projects.value = mockProjects
    return mockProjects
  }

  function getProjectById(id) {
    currentProject.value = mockProjects.find(p => p.id === Number(id))
    return currentProject.value
  }

  function createProject(projectData) {
    const newProject = {
      id: Date.now(),
      ...projectData,
      create_time: new Date().toISOString(),
      member_count: 1,
      requirement_count: 0,
      progress: 0,
      status: 1
    }
    mockProjects.push(newProject)
    return newProject
  }

  return {
    projects,
    currentProject,
    fetchProjects,
    getProjectById,
    createProject
  }
})