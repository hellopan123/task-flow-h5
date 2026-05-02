import axios from 'axios'

export const uploadApi = {
  // 上传文件 - 使用 FormData
  upload: (file) => {
    const formData = new FormData()
    formData.append('file', file)
    // 直接使用 axios 上传，绕过 request 的 JSON 格式限制
    return axios.post('/api/common/upload_file', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
        'app-id': 'app_h5'
      }
    })
  },
}