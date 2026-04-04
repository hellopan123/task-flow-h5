import { createApp } from 'vue'
import { createPinia } from 'pinia'
import Vant from 'vant'
import 'vant/lib/index.css'
import router from './router'
import App from './App.vue'
import './style.css'

const app = createApp(App)
const pinia = createPinia()

// 全局注册 Vant
app.use(Vant)

app.use(pinia)
app.use(router)
app.mount('#app')