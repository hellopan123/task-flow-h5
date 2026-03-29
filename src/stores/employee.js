import { defineStore } from 'pinia'
import { ref } from 'vue'
import { memberApi } from '@/api'

export const useEmployeeStore = defineStore('employee', () => {
  const employees = ref([])
  const currentEmployee = ref(null)
  const loading = ref(false)
  const total = ref(0)

  // 获取员工列表
  async function fetchEmployees(params = {}) {
    loading.value = true
    try {
      const result = await memberApi.getList(params)
      employees.value = result.list || []
      total.value = result.count || 0
      return employees.value
    } catch (error) {
      console.error('获取员工列表失败:', error)
      employees.value = []
      return []
    } finally {
      loading.value = false
    }
  }

  // 搜索员工
  async function searchEmployees(keyword) {
    loading.value = true
    try {
      const result = await memberApi.search(keyword)
      employees.value = result || []
      return employees.value
    } catch (error) {
      console.error('搜索员工失败:', error)
      return []
    } finally {
      loading.value = false
    }
  }

  // 获取员工详情
  async function getEmployeeById(id) {
    try {
      return await memberApi.getInfo(id)
    } catch (error) {
      console.error('获取用户信息失败:', error)
      return []
    }
    // currentEmployee.value = employees.value.find(e => e.id === Number(id))
    // return currentEmployee.value
  }

  // 添加员工
  async function createEmployee(employeeData) {
    loading.value = true
    try {
      const result = await memberApi.add(employeeData)
      employees.value.unshift(result)
      return result
    } catch (error) {
      console.error('添加员工失败:', error)
      throw error
    } finally {
      loading.value = false
    }
  }

  // 搜索用户（用于添加员工）
  async function searchUsers(keyword) {
    try {
      return await memberApi.searchUser(keyword)
    } catch (error) {
      console.error('搜索用户失败:', error)
      return []
    }
  }

  // 移除员工
  async function removeEmployee(userId) {
    loading.value = true
    try {
      await memberApi.remove(userId)
      employees.value = employees.value.filter(e => e.id !== userId)
    } catch (error) {
      console.error('移除员工失败:', error)
      throw error
    } finally {
      loading.value = false
    }
  }

  // 更新员工信息
  async function updateEmployee(id, employeeData) {
    loading.value = true
    try {
      const result = await memberApi.update({ id, ...employeeData })
      const index = employees.value.findIndex(e => e.id === id)
      if (index !== -1) {
        employees.value[index] = result
      }
      return result
    } catch (error) {
      console.error('更新员工失败:', error)
      throw error
    } finally {
      loading.value = false
    }
  }

  return {
    employees,
    currentEmployee,
    loading,
    total,
    fetchEmployees,
    searchEmployees,
    getEmployeeById,
    createEmployee,
    searchUsers,
    removeEmployee,
    updateEmployee
  }
})