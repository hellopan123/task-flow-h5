import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useEmployeeStore = defineStore('employee', () => {
  const employees = ref([])
  const currentEmployee = ref(null)

  const mockEmployees = [
    {
      id: 1,
      nickname: '张三',
      phone: '13888888888',
      email: 'zhangsan@example.com',
      position: '产品经理',
      dept_id: 1,
      gender: 1,
      status: 1,
      create_time: '2024-01-01 10:00:00',
      task_stats: { pending: 5, in_progress: 3, completed: 12, closed: 2 }
    },
    {
      id: 2,
      nickname: '李四',
      phone: '13999999999',
      email: 'lisi@example.com',
      position: '开发工程师',
      dept_id: 2,
      gender: 1,
      status: 1,
      create_time: '2024-01-05 10:00:00',
      task_stats: { pending: 3, in_progress: 5, completed: 20, closed: 3 }
    },
    {
      id: 3,
      nickname: '王五',
      phone: '13777777777',
      email: 'wangwu@example.com',
      position: '开发工程师',
      dept_id: 2,
      gender: 1,
      status: 1,
      create_time: '2024-01-10 10:00:00',
      task_stats: { pending: 4, in_progress: 2, completed: 15, closed: 1 }
    },
    {
      id: 4,
      nickname: '赵六',
      phone: '13666666666',
      email: 'zhaoliu@example.com',
      position: 'UI设计师',
      dept_id: 3,
      gender: 2,
      status: 1,
      create_time: '2024-01-15 10:00:00',
      task_stats: { pending: 2, in_progress: 1, completed: 8, closed: 1 }
    },
    {
      id: 5,
      nickname: '钱七',
      phone: '13555555555',
      email: 'qianqi@example.com',
      position: '测试工程师',
      dept_id: 2,
      gender: 1,
      status: 2,
      create_time: '2024-01-20 10:00:00',
      task_stats: { pending: 0, in_progress: 0, completed: 5, closed: 0 }
    }
  ]

  function fetchEmployees(search = '') {
    if (search) {
      employees.value = mockEmployees.filter(e =>
        e.nickname.includes(search) ||
        e.phone.includes(search) ||
        e.email.includes(search)
      )
    } else {
      employees.value = mockEmployees
    }
    return employees.value
  }

  function getEmployeeById(id) {
    currentEmployee.value = mockEmployees.find(e => e.id === Number(id))
    return currentEmployee.value
  }

  function createEmployee(employeeData) {
    const newEmployee = {
      id: Date.now(),
      ...employeeData,
      create_time: new Date().toISOString(),
      task_stats: { pending: 0, in_progress: 0, completed: 0, closed: 0 }
    }
    mockEmployees.push(newEmployee)
    return newEmployee
  }

  function updateEmployee(id, employeeData) {
    const index = mockEmployees.findIndex(e => e.id === id)
    if (index !== -1) {
      Object.assign(mockEmployees[index], employeeData)
      return mockEmployees[index]
    }
    return null
  }

  return {
    employees,
    currentEmployee,
    fetchEmployees,
    getEmployeeById,
    createEmployee,
    updateEmployee
  }
})