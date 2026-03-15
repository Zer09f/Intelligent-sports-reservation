<template>
  <div class="user-layout">
    <!-- Premium Navigation Bar -->
    <header class="user-header" :class="{ 'header-scrolled': isScrolled }">
      <div class="header-content">
        <!-- Logo -->
        <div class="logo" @click="$router.push('/user/')">
          <div class="logo-icon">
            <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
              <rect width="32" height="32" rx="8" fill="#1E3A8A"/>
              <path d="M8 12h4v12H8V12zm6-4h4v16h-4V8zm6 6h4v10h-4V14z" fill="white"/>
            </svg>
          </div>
          <span class="logo-text">GymSys</span>
        </div>

        <!-- Desktop Navigation -->
        <nav class="desktop-nav">
          <router-link
            v-for="item in navItems"
            :key="item.path"
            :to="item.path"
            class="nav-link"
            :class="{ 'nav-link-active': isActive(item.path) }"
          >
            <component :is="item.icon" class="nav-icon" />
            {{ item.label }}
          </router-link>
        </nav>

        <!-- Actions -->
        <div class="header-actions">
          <template v-if="isLoggedIn">
            <el-dropdown trigger="click" placement="bottom-end">
              <div class="user-avatar-trigger cursor-pointer">
                <el-avatar :size="36" :src="avatar" class="user-avatar" />
                <span class="nick-name">{{ nickName }}</span>
                <svg class="chevron-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                  <polyline points="6 9 12 15 18 9"/>
                </svg>
              </div>
              <template #dropdown>
                <el-dropdown-menu class="user-dropdown">
                  <el-dropdown-item @click="$router.push('/user/center')">
                    <svg class="dropdown-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"/></svg>
                    个人中心
                  </el-dropdown-item>
                  <el-dropdown-item @click="$router.push('/user/my-bookings')">
                    <svg class="dropdown-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                    我的订单
                  </el-dropdown-item>
                  <el-dropdown-item v-if="isAdmin" divided @click="$router.push('/')">
                    <svg class="dropdown-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>
                    进入管理端
                  </el-dropdown-item>
                  <el-dropdown-item divided @click="handleLogout" class="logout-item">
                    <svg class="dropdown-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                    退出登录
                  </el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </template>
          <button v-else class="login-btn" @click="$router.push('/login')">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="btn-icon"><path d="M15 3h4a2 2 0 012 2v14a2 2 0 01-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
            登录 / 注册
          </button>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="user-main">
      <router-view />
    </main>

    <!-- Premium Footer -->
    <footer class="user-footer">
      <div class="footer-content">
        <div class="footer-brand">
          <div class="logo" style="cursor: default">
            <div class="logo-icon">
              <svg width="28" height="28" viewBox="0 0 32 32" fill="none">
                <rect width="32" height="32" rx="8" fill="#1E3A8A"/>
                <path d="M8 12h4v12H8V12zm6-4h4v16h-4V8zm6 6h4v10h-4V14z" fill="white"/>
              </svg>
            </div>
            <span class="logo-text">GymSys</span>
          </div>
          <p class="footer-tagline">让运动成为生活的一部分</p>
        </div>
        <div class="footer-links">
          <div class="footer-col" v-for="col in footerLinks" :key="col.title">
            <h4 class="footer-col-title">{{ col.title }}</h4>
            <ul>
              <li v-for="link in col.links" :key="link.label">
                <router-link :to="link.path" class="footer-link">{{ link.label }}</router-link>
              </li>
            </ul>
          </div>
        </div>
      </div>
      <div class="footer-bottom">
        <p>© 2026 GymSys 体育场地管理系统. All rights reserved.</p>
      </div>
    </footer>

    <!-- AI Assistant -->
    <GymAiAssistant />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import useUserStore from '@/store/modules/user'
import GymAiAssistant from '@/components/AiAssistant/GymAiAssistant.vue'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const isScrolled = ref(false)

const isLoggedIn = computed(() => !!userStore.token)
const nickName = computed(() => userStore.nickName || userStore.name || '用户')
const avatar = computed(() => userStore.avatar)
const isAdmin = computed(() => userStore.roles && userStore.roles.includes('admin'))

const navItems = [
  { path: '/user/', label: '首页', icon: 'HomeIcon' },
  { path: '/user/news', label: '最新资讯', icon: 'NewsIcon' },
  { path: '/user/videos', label: '教学视频', icon: 'VideoIcon' },
  { path: '/user/center', label: '个人中心', icon: 'UserIcon' },
  { path: '/user/my-bookings', label: '我的订单', icon: 'BookingIcon' },
]

const footerLinks = [
  {
    title: '场馆服务',
    links: [
      { label: '场馆列表', path: '/user/' },
      { label: '在线预订', path: '/user/' },
      { label: '我的订单', path: '/user/my-bookings' },
    ]
  },
  {
    title: '精彩内容',
    links: [
      { label: '最新资讯', path: '/user/news' },
      { label: '教学视频', path: '/user/videos' },
    ]
  },
  {
    title: '我的账户',
    links: [
      { label: '个人中心', path: '/user/center' },
      { label: '登录 / 注册', path: '/login' },
    ]
  }
]

const isActive = (path) => {
  if (path === '/user/') return route.path === '/user/' || route.path === '/user'
  return route.path.startsWith(path)
}

const handleLogout = () => {
  userStore.logOut().then(() => {
    location.href = '/user/'
  })
}

const handleScroll = () => {
  isScrolled.value = window.scrollY > 20
}

onMounted(() => window.addEventListener('scroll', handleScroll))
onUnmounted(() => window.removeEventListener('scroll', handleScroll))
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@400;500;600;700;800&family=Barlow:wght@300;400;500;600;700&display=swap');

/* ===== Layout ===== */
.user-layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  font-family: 'Barlow', 'PingFang SC', sans-serif;
  background: #F8FAFF;
}

/* ===== Header ===== */
.user-header {
  height: 68px;
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border-bottom: 1px solid rgba(30, 58, 138, 0.08);
  position: sticky;
  top: 0;
  z-index: 200;
  transition: all 0.3s ease;
}

.header-scrolled {
  background: rgba(255, 255, 255, 0.98);
  box-shadow: 0 4px 20px rgba(30, 58, 138, 0.1);
}

.header-content {
  max-width: 1280px;
  margin: 0 auto;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
  gap: 24px;
}

/* ===== Logo ===== */
.logo {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
  flex-shrink: 0;
  text-decoration: none;
}

.logo-icon {
  display: flex;
  align-items: center;
  justify-content: center;
}

.logo-text {
  font-family: 'Barlow Condensed', sans-serif;
  font-size: 24px;
  font-weight: 800;
  background: linear-gradient(135deg, #1E3A8A 0%, #3B82F6 100%);
  background-clip: text;
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  letter-spacing: 0.5px;
}

/* ===== Navigation ===== */
.desktop-nav {
  display: flex;
  align-items: center;
  gap: 4px;
  flex: 1;
  justify-content: center;
}

.nav-link {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 500;
  color: #64748B;
  text-decoration: none;
  transition: all 0.2s ease;
  white-space: nowrap;
}

.nav-link:hover {
  color: #1E3A8A;
  background: rgba(30, 58, 138, 0.06);
}

.nav-link-active {
  color: #1E3A8A;
  background: rgba(30, 58, 138, 0.08);
  font-weight: 600;
}

.nav-icon {
  width: 16px;
  height: 16px;
  flex-shrink: 0;
  display: none;
}

/* ===== User Actions ===== */
.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-shrink: 0;
}

.user-avatar-trigger {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 5px 12px 5px 5px;
  border-radius: 50px;
  transition: background 0.2s;
  border: 1px solid transparent;
}

.user-avatar-trigger:hover {
  background: #F1F5F9;
  border-color: #E2E8F0;
}

.user-avatar {
  flex-shrink: 0;
}

.nick-name {
  font-size: 14px;
  font-weight: 600;
  color: #1E293B;
  max-width: 90px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.chevron-icon {
  width: 14px;
  height: 14px;
  color: #94A3B8;
}

.login-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 22px;
  background: #1E3A8A;
  color: white;
  border: none;
  border-radius: 50px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s ease;
  font-family: inherit;
}

.login-btn:hover {
  background: #1d4ed8;
  transform: translateY(-1px);
  box-shadow: 0 6px 20px rgba(30, 58, 138, 0.35);
}

.btn-icon {
  width: 16px;
  height: 16px;
}

/* ===== Dropdown ===== */
.dropdown-icon {
  width: 14px;
  height: 14px;
  margin-right: 8px;
  color: #64748B;
  flex-shrink: 0;
}

.logout-item {
  color: #EF4444 !important;
}

/* ===== Main ===== */
.user-main {
  flex: 1;
  padding: 0;
}

/* ===== Footer ===== */
.user-footer {
  background: #0F172A;
  padding: 56px 0 0 0;
  margin-top: auto;
}

.footer-content {
  max-width: 1280px;
  margin: 0 auto;
  padding: 0 24px 48px;
  display: flex;
  gap: 60px;
}

.footer-brand {
  flex-shrink: 0;
}

.footer-tagline {
  margin: 16px 0 0;
  color: #64748B;
  font-size: 14px;
  line-height: 1.6;
  max-width: 200px;
}

.footer-links {
  display: flex;
  gap: 48px;
  flex: 1;
  flex-wrap: wrap;
}

.footer-col-title {
  font-size: 12px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 1.2px;
  color: #94A3B8;
  margin: 0 0 16px;
}

.footer-col ul {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.footer-link {
  text-decoration: none;
  color: #64748B;
  font-size: 14px;
  transition: color 0.2s;
}

.footer-link:hover {
  color: #3B82F6;
}

.footer-bottom {
  border-top: 1px solid #1E293B;
  padding: 20px 24px;
  text-align: center;
  color: #475569;
  font-size: 13px;
}

/* ===== Logo in Footer ===== */
.user-footer .logo-text {
  background: linear-gradient(135deg, #3B82F6 0%, #60A5FA 100%);
  background-clip: text;
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.cursor-pointer { cursor: pointer; }
</style>
