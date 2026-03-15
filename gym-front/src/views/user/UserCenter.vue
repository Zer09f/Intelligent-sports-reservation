<template>
  <div class="user-center">
    <!-- ===== Premium Profile Header ===== -->
    <div class="profile-header">
      <div class="profile-header-inner">
        <div class="avatar-section">
          <el-upload
            class="avatar-uploader"
            action="#"
            :auto-upload="false"
            :show-file-list="false"
            :on-change="handleAvatarChange"
          >
            <div class="avatar-wrapper">
              <el-avatar :size="110" class="user-avatar" :src="avatarUrl">
                <el-icon :size="40"><user-filled /></el-icon>
              </el-avatar>
              <div class="avatar-edit-icon">
                <el-icon :size="18"><camera-filled /></el-icon>
              </div>
            </div>
          </el-upload>
        </div>
        
        <div class="profile-main-info">
          <h1 class="user-display-name">{{ userInfo.nickName || userInfo.userName || 'GymSys 用户' }}</h1>
          <div class="user-meta-tags">
            <span class="meta-badge" v-if="userInfo.phonenumber">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="meta-icon"><path d="M22 16.92v3a2 2 0 01-2.18 2 19.79 19.79 0 01-8.63-3.07 19.5 19.5 0 01-6-6 19.79 19.79 0 01-3.07-8.67A2 2 0 014.11 2h3a2 2 0 012 1.72 12.81 12.81 0 00.7 2.81 2 2 0 01-.45 2.11L8.09 9.91a16 16 0 006 6l1.27-1.27a2 2 0 012.11-.45 12.84 12.84 0 002.81.7A2 2 0 0122 16.92z"/></svg>
              {{ maskPhone(userInfo.phonenumber) }}
            </span>
            <span class="meta-badge" v-if="userInfo.createTime">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="meta-icon"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
              {{ formatDate(userInfo.createTime) }} 加入
            </span>
          </div>
          
          <div class="stats-row">
            <div class="stat-block">
              <span class="stat-value">{{ orderCount }}</span>
              <span class="stat-desc">总预约</span>
            </div>
            <div class="stat-divider"></div>
            <div class="stat-block">
              <span class="stat-value">0</span>
              <span class="stat-desc">积分</span>
            </div>
            <div class="stat-divider"></div>
            <div class="stat-block">
              <span class="stat-value">{{ favoriteCount }}</span>
              <span class="stat-desc">收藏</span>
            </div>
            <div class="stat-divider"></div>
            <div class="stat-block">
              <span class="stat-value">{{ videoCount }}</span>
              <span class="stat-desc">我的视频</span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- ===== Main Workspace Area ===== -->
    <div class="workspace-container">
      <div class="workspace-layout">
        <!-- Sidebar Navigation -->
        <aside class="workspace-sidebar">
          <nav class="nav-pill-group">
            <button 
              v-for="item in menuItems" 
              :key="item.key"
              class="nav-pill-btn"
              :class="{ 'pill-active': activeTab === item.key }"
              @click="handleTabChange(item.key)"
            >
              <component :is="item.icon" class="pill-icon" />
              <span>{{ item.label }}</span>
              <svg v-if="activeTab === item.key" class="active-indicator" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="9 18 15 12 9 6"/></svg>
            </button>
          </nav>
        </aside>

        <!-- Dynamic Content Panel -->
        <main class="workspace-content">
          <transition name="panel-fade" mode="out-in">
            <!-- Profile Info Panel -->
            <div class="panel-box" v-if="activeTab === 'profile'" key="profile">
              <div class="panel-heading">
                <div class="heading-text">
                  <h2 class="panel-title">个人基本资料</h2>
                  <p class="panel-subtitle">管理您的账户信息，以便我们为您提供更好的服务</p>
                </div>
                <button v-if="!isEditing" class="action-edit-btn" @click="isEditing = true">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="btn-icon-sm"><path d="M11 4H4a2 2 0 00-2 2v14a2 2 0 002 2h14a2 2 0 002-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 013 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                  编辑资料
                </button>
              </div>

              <el-form :model="profileForm" label-position="top" class="premium-form" :disabled="!isEditing">
                <div class="form-grid">
                  <el-form-item label="登录账号">
                    <el-input v-model="profileForm.userName" disabled class="premium-input-locked" />
                  </el-form-item>
                  <el-form-item label="显示昵称">
                    <el-input v-model="profileForm.nickName" placeholder="起个响亮的昵称吧" />
                  </el-form-item>
                  <el-form-item label="手机号码" :class="{ 'has-error': phoneError && isEditing }">
                    <el-input 
                      v-model="profileForm.phonenumber" 
                      placeholder="常用的联系电话" 
                      maxlength="11"
                      @input="phoneError = ''"
                    />
                    <span v-if="phoneError && isEditing" class="form-error-hint">{{ phoneError }}</span>
                  </el-form-item>
                  <el-form-item label="电子邮箱">
                    <el-input v-model="profileForm.email" placeholder="example@gymsys.com" />
                  </el-form-item>
                </div>
                
                <el-form-item label="性别选择">
                  <div class="gender-selection">
                    <label class="gender-option" :class="{ 'gender-active': profileForm.sex === '0' }">
                      <input type="radio" value="0" v-model="profileForm.sex" :disabled="!isEditing" />
                      <span class="radio-custom"></span>
                      <span>男士</span>
                    </label>
                    <label class="gender-option" :class="{ 'gender-active': profileForm.sex === '1' }">
                      <input type="radio" value="1" v-model="profileForm.sex" :disabled="!isEditing" />
                      <span class="radio-custom"></span>
                      <span>女士</span>
                    </label>
                  </div>
                </el-form-item>

                <div class="panel-foot-actions" v-if="isEditing">
                  <button class="btn-save-primary" :disabled="saving" @click="saveProfile">
                    <span v-if="saving" class="loading-spinner"></span>
                    保存更改
                  </button>
                  <button class="btn-cancel-flat" @click="cancelEdit">取消</button>
                </div>
              </el-form>
            </div>

            <!-- Security/Password Panel -->
            <div class="panel-box" v-else-if="activeTab === 'password'" key="password">
              <div class="panel-heading">
                <div class="heading-text">
                  <h2 class="panel-title">账号安全设置</h2>
                  <p class="panel-subtitle">定期更换密码有助于保护您的账号安全</p>
                </div>
              </div>

              <el-form :model="passwordForm" label-position="top" class="premium-form security-form">
                <el-form-item label="当前登录密码">
                  <el-input v-model="passwordForm.oldPassword" type="password" show-password placeholder="验证当前身份" />
                </el-form-item>
                <div class="password-strength-grid">
                  <el-form-item label="设置新密码">
                    <el-input v-model="passwordForm.newPassword" type="password" show-password placeholder="建议包含字母与数字" />
                  </el-form-item>
                  <el-form-item label="确认新密码">
                    <el-input v-model="passwordForm.confirmPassword" type="password" show-password placeholder="请再次输入新密码" />
                  </el-form-item>
                </div>

                <div class="panel-foot-actions">
                  <button class="btn-save-primary" :disabled="pwdSaving" @click="changePassword">更新安全密码</button>
                  <button class="btn-reset-flat" @click="resetPasswordForm">重置填写</button>
                </div>
              </el-form>
            </div>

            <!-- Favorites Panel -->
            <div class="panel-box" v-else-if="activeTab === 'favorites'" key="favorites">
              <div class="panel-heading">
                <div class="heading-text">
                  <h2 class="panel-title">我的心愿单</h2>
                  <p class="panel-subtitle">您收藏的场馆会显示在这里，方便随时开启运动模式</p>
                </div>
              </div>

              <div v-loading="favoritesLoading" class="favorites-container">
                <div class="fav-grid" v-if="favorites.length > 0">
                  <div class="fav-item-card" v-for="item in favorites" :key="item.favoriteId" @click="$router.push('/user/venue/' + item.venueId)">
                    <div class="fav-card-body">
                      <div class="fav-main">
                        <h4 class="fav-name">{{ item.params.venueName }}</h4>
                        <p class="fav-address">
                          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="icon-inline"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/><circle cx="12" cy="10" r="3"/></svg>
                          {{ item.params.address }}
                        </p>
                        <div class="fav-price">
                          <span class="price-val">¥{{ item.params.minPrice }}</span>
                          <span class="price-unit">/时起</span>
                        </div>
                      </div>
                      <button class="fav-unstar-btn" @click.stop="handleCancelFavorite(item.venueId)" title="取消收藏">
                        <svg viewBox="0 0 24 24" fill="#F59E0B" stroke="#F59E0B" stroke-width="1"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                      </button>
                    </div>
                  </div>
                </div>
                <div v-else class="panel-empty-state">
                  <div class="empty-illu">🌟</div>
                  <p>心愿单还是空的，去发现喜欢的场馆吧</p>
                  <button class="empty-action-btn" @click="$router.push('/user/')">去逛逛</button>
                </div>
              </div>
            </div>

            <!-- Videos Panel -->
            <div class="panel-box" v-else-if="activeTab === 'videos'" key="videos">
              <div class="panel-heading">
                <div class="heading-text">
                  <h2 class="panel-title">我的视频创作</h2>
                  <p class="panel-subtitle">记录运动瞬间，与大家分享您的进阶之路</p>
                </div>
              </div>

              <div v-loading="videosLoading" class="videos-management">
                <div class="video-modern-grid" v-if="myVideos.length > 0">
                  <div class="video-row-card" v-for="video in myVideos" :key="video.videoId">
                    <div class="video-meta-info">
                      <div class="video-title-wrap">
                        <h4 class="video-heading">{{ video.title }}</h4>
                        <div class="video-status-pills">
                          <span class="status-pill" :class="'pill-' + statusMap[video.status].type">
                            {{ statusMap[video.status].label }}
                          </span>
                        </div>
                      </div>
                      <div class="video-details-bar">
                        <span class="v-detail">
                          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="v-icon"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                          {{ video.views }} 播放
                        </span>
                        <span class="v-detail" v-if="video.rejectReason">
                          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="v-icon icon-danger"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
                          驳回原因: {{ video.rejectReason }}
                        </span>
                      </div>
                    </div>
                    <div class="video-actions-area">
                      <button class="btn-delete-ghost" @click.stop="handleDeleteVideo(video.videoId)">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="btn-icon-sm"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/><line x1="10" y1="11" x2="10" y2="17"/><line x1="14" y1="11" x2="14" y2="17"/></svg>
                        移除
                      </button>
                    </div>
                  </div>
                </div>
                <div v-else class="panel-empty-state">
                  <div class="empty-illu">🎬</div>
                  <p>还没有上传过任何教学或运动视频</p>
                </div>
              </div>
            </div>
          </transition>
        </main>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, markRaw } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  UserFilled, CameraFilled, User, Lock, Star, VideoPlay
} from '@element-plus/icons-vue'
import { getUserProfile, updateUserProfile, updateUserPwd, uploadAvatar } from '@/api/system/user'
import { myBookings } from '@/api/gym/booking'
import { listFavorite, cancelFavorite } from '@/api/gym/favorite'
import { listMyVideo, delVideo } from '@/api/gym/video'
import useUserStore from '@/store/modules/user'
import defAva from '@/assets/images/profile.jpg'

const userStore = useUserStore()

const activeTab = ref('profile')
const isEditing = ref(false)
const saving = ref(false)
const pwdSaving = ref(false)
const phoneError = ref('')

const menuItems = [
  { key: 'profile', label: '基本资料', icon: markRaw(User) },
  { key: 'password', label: '安全设置', icon: markRaw(Lock) },
  { key: 'favorites', label: '我的收藏', icon: markRaw(Star) },
  { key: 'videos', label: '视频创作', icon: markRaw(VideoPlay) }
]

const statusMap = {
  0: { label: '审核中', type: 'warning' },
  1: { label: '已发布', type: 'success' },
  2: { label: '未通过', type: 'danger' }
}

// ========== User Data ==========
const userInfo = ref({})
const avatarUrl = ref(userStore.avatar || defAva)
const orderCount = ref(0)
const favoriteCount = ref(0)
const videoCount = ref(0)

const favorites = ref([])
const favoritesLoading = ref(false)

const myVideos = ref([])
const videosLoading = ref(false)

const profileForm = ref({ userName: '', nickName: '', phonenumber: '', email: '', sex: '0' })
const passwordForm = ref({ oldPassword: '', newPassword: '', confirmPassword: '' })

onMounted(() => {
  loadProfile()
  loadOrders()
  loadFavorites()
  loadMyVideos()
})

async function loadProfile() {
  try {
    const res = await getUserProfile()
    if (res.data) {
      userInfo.value = res.data
      profileForm.value = {
        userName: res.data.userName || '',
        nickName: res.data.nickName || '',
        phonenumber: res.data.phonenumber || '',
        email: res.data.email || '',
        sex: res.data.sex || '0'
      }
      if (res.data.avatar) {
        const fullUrl = res.data.avatar.startsWith('http') 
          ? res.data.avatar 
          : import.meta.env.VITE_APP_BASE_API + res.data.avatar
        avatarUrl.value = fullUrl
        userStore.avatar = fullUrl
      }
    }
  } catch {}
}

async function saveProfile() {
  const phone = profileForm.value.phonenumber
  if (!/^1[3-9]\d{9}$/.test(phone)) {
    phoneError.value = '格式不正确'
    return ElMessage.warning('请输入正确的手机号')
  }
  
  saving.value = true
  try {
    await updateUserProfile({
      nickName: profileForm.value.nickName,
      phonenumber: profileForm.value.phonenumber,
      email: profileForm.value.email,
      sex: profileForm.value.sex
    })
    ElMessage.success('配置已保存')
    isEditing.value = false
    userStore.nickName = profileForm.value.nickName
    await loadProfile()
  } catch (e) {
    ElMessage.error(e.msg || '保存失败')
  } finally { saving.value = false }
}

function cancelEdit() {
  isEditing.value = false
  phoneError.value = ''
  loadProfile()
}

async function handleAvatarChange(file) {
  const formData = new FormData()
  formData.append('avatarfile', file.raw)
  try {
    const res = await uploadAvatar(formData)
    if (res.imgUrl) {
      const fullUrl = res.imgUrl.startsWith('http') ? res.imgUrl : import.meta.env.VITE_APP_BASE_API + res.imgUrl
      avatarUrl.value = fullUrl
      userStore.avatar = fullUrl
      ElMessage.success('头像焕然一新')
    }
  } catch { ElMessage.error('上传失败') }
}

async function changePassword() {
  if (!passwordForm.value.oldPassword || !passwordForm.value.newPassword) return ElMessage.warning('请填写完整')
  if (passwordForm.value.newPassword !== passwordForm.value.confirmPassword) return ElMessage.error('密码不一致')
  
  pwdSaving.value = true
  try {
    await updateUserPwd(passwordForm.value.oldPassword, passwordForm.value.newPassword)
    ElMessage.success('身份验证已更新')
    resetPasswordForm()
  } catch (e) { ElMessage.error(e.msg || '更新失败') }
  finally { pwdSaving.value = false }
}

const resetPasswordForm = () => passwordForm.value = { oldPassword: '', newPassword: '', confirmPassword: '' }

async function loadOrders() {
  try {
    const res = await myBookings()
    orderCount.value = res.total || 0
  } catch {}
}

async function loadFavorites() {
  favoritesLoading.value = true
  try {
    const res = await listFavorite()
    favorites.value = res.rows || []
    favoriteCount.value = res.total || 0
  } finally { favoritesLoading.value = false }
}

async function handleCancelFavorite(venueId) {
  try {
    await ElMessageBox.confirm('确定不再关注这个场馆吗?', '提示', { confirmButtonText: '确定', cancelButtonText: '取消', type: 'warning' })
    await cancelFavorite(venueId)
    ElMessage.success('已移出心愿单')
    loadFavorites()
  } catch {}
}

async function loadMyVideos() {
  videosLoading.value = true
  try {
    const res = await listMyVideo()
    myVideos.value = res.rows || []
    videoCount.value = res.total || 0
  } finally { videosLoading.value = false }
}

async function handleDeleteVideo(videoId) {
  try {
    await ElMessageBox.confirm('这操作无法撤销，确定删除视频吗?', '警告', { type: 'error' })
    await delVideo(videoId)
    loadMyVideos()
  } catch {}
}

const handleTabChange = (key) => activeTab.value = key
const formatDate = (s) => s ? s.substring(0, 7) : ''
const maskPhone = (p) => p ? p.substring(0, 3) + '****' + p.substring(7) : ''
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700;800&family=Barlow:wght@400;500;600;700&display=swap');

.user-center {
  min-height: 100vh;
  background: #F8FAFF;
  font-family: 'Barlow', 'PingFang SC', sans-serif;
}

/* ===== Premium Header ===== */
.profile-header {
  background: linear-gradient(135deg, #0F172A 0%, #1E3A8A 50%, #3B82F6 100%);
  padding: 40px 0 32px;
  position: relative;
  overflow: hidden;
}

.profile-header::after {
  content: '';
  position: absolute;
  top: -20%; right: -10%;
  width: 500px; height: 500px;
  background: radial-gradient(circle, rgba(255,255,255,0.05) 0%, transparent 70%);
  border-radius: 50%;
}

.profile-header-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 24px;
  display: flex;
  align-items: center;
  gap: 32px;
  position: relative;
  z-index: 2;
}

.avatar-wrapper {
  position: relative;
  border-radius: 50%;
  padding: 3px;
  background: linear-gradient(135deg, rgba(255,255,255,0.5), transparent);
}

.user-avatar {
  border: 3px solid #fff;
  box-shadow: 0 8px 24px rgba(0,0,0,0.15);
  background: #F1F5F9;
}

.avatar-edit-icon {
  position: absolute;
  bottom: 2px; right: 2px;
  width: 28px; height: 28px;
  background: #F97316;
  color: white;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 2px solid #1E3A8A;
  box-shadow: 0 4px 8px rgba(0,0,0,0.1);
}

.user-display-name {
  font-family: 'Barlow Condensed', sans-serif;
  font-size: 30px;
  font-weight: 800;
  color: #fff;
  margin: 0 0 8px;
  letter-spacing: 0.5px;
}

.user-meta-tags {
  display: flex;
  gap: 12px;
  margin-bottom: 20px;
}

.meta-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 5px 12px;
  background: rgba(255,255,255,0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255,255,255,0.15);
  border-radius: 50px;
  color: #E2E8F0;
  font-size: 12px;
  font-weight: 500;
}

.meta-icon { width: 12px; height: 12px; opacity: 0.8; }

.stats-row {
  display: flex;
  align-items: center;
  gap: 24px;
}

.stat-block {
  text-align: center;
}

.stat-value {
  display: block;
  font-size: 24px;
  font-weight: 800;
  color: #fff;
  line-height: 1;
  margin-bottom: 2px;
}

.stat-desc {
  font-size: 11px;
  text-transform: uppercase;
  letter-spacing: 0.8px;
  color: rgba(255,255,255,0.6);
  font-weight: 600;
}

.stat-divider {
  width: 1px; height: 20px;
  background: rgba(255,255,255,0.12);
}

/* ===== Workspace ===== */
.workspace-container {
  max-width: 1200px;
  margin: -30px auto 80px;
  padding: 0 24px;
  position: relative;
  z-index: 10;
}

.workspace-layout {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 28px;
}

/* Sidebar Nav */
.workspace-sidebar {
  background: white;
  border-radius: 20px;
  padding: 16px;
  box-shadow: 0 10px 30px rgba(30,58,138,0.06);
  border: 1px solid #E2E8F0;
  height: max-content;
}

.nav-pill-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.nav-pill-btn {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 20px;
  border: none;
  background: transparent;
  border-radius: 14px;
  color: #64748B;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
  text-align: left;
  position: relative;
}

.nav-pill-btn:hover {
  background: #F8FAFF;
  color: #1E3A8A;
}

.pill-active {
  background: #EFF6FF;
  color: #2563EB;
}

.pill-icon { width: 18px; height: 18px; }

.active-indicator {
  position: absolute;
  right: 16px;
  width: 14px; height: 14px;
}

/* Content Panel */
.workspace-content {
  min-height: 500px;
}

.panel-box {
  background: white;
  border-radius: 20px;
  padding: 36px;
  box-shadow: 0 10px 30px rgba(30,58,138,0.06);
  border: 1px solid #E2E8F0;
}

.panel-heading {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 40px;
}

.panel-title {
  font-size: 22px;
  font-weight: 700;
  color: #0F172A;
  margin: 0 0 6px;
}

.panel-subtitle {
  font-size: 14px;
  color: #94A3B8;
  margin: 0;
}

.action-edit-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 18px;
  background: #EFF6FF;
  color: #2563EB;
  border: 1.5px solid #BFDBFE;
  border-radius: 12px;
  font-size: 13px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s;
}

.action-edit-btn:hover { background: #E0E7FF; border-color: #A5B4FC; }

/* Forms */
.premium-form :deep(.el-form-item__label) {
  font-weight: 700;
  color: #475569;
  font-size: 13px;
  margin-bottom: 8px;
  padding: 0;
}

.premium-input-locked :deep(.el-input__wrapper) {
  background: #F1F5F9;
  box-shadow: none;
}

.form-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 24px;
}

.gender-selection {
  display: flex;
  gap: 12px;
}

.gender-option {
  max-width: 140px;
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  height: 44px;
  border: 2px solid #E2E8F0;
  border-radius: 10px;
  cursor: pointer;
  font-weight: 600;
  color: #64748B;
  transition: all 0.2s;
}

.gender-option input { display: none; }

.radio-custom {
  width: 16px; height: 16px;
  border: 2px solid #CBD5E1;
  border-radius: 50%;
  position: relative;
}

.gender-active { background: #F8FAFF; border-color: #3B82F6; color: #1E3A8A; }
.gender-active .radio-custom { border-color: #3B82F6; }
.gender-active .radio-custom::after {
  content: '';
  position: absolute;
  top: 3px; left: 3px;
  width: 6px; height: 6px;
  background: #3B82F6;
  border-radius: 50%;
}

.panel-foot-actions {
  margin-top: 40px;
  padding-top: 24px;
  border-top: 1px solid #F1F5F9;
  display: flex;
  gap: 12px;
}

.btn-save-primary {
  padding: 12px 32px;
  background: #1E3A8A;
  color: white;
  border: none;
  border-radius: 12px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-save-primary:hover { background: #1d4ed8; transform: translateY(-1px); }

.btn-cancel-flat {
  padding: 12px 24px;
  background: transparent;
  color: #64748B;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  font-weight: 600;
  cursor: pointer;
}

/* Security */
.password-strength-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 24px;
}

/* Favorites Grid */
.fav-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 20px;
}

.fav-item-card {
  background: #F8FAFF;
  border: 1px solid #E2E8F0;
  border-radius: 16px;
  padding: 20px;
  cursor: pointer;
  transition: all 0.2s;
}

.fav-item-card:hover {
  background: white;
  border-color: #3B82F6;
  box-shadow: 0 10px 20px rgba(59,130,246,0.1);
}

.fav-card-body {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.fav-name { font-size: 16px; font-weight: 700; color: #1E293B; margin: 0 0 8px; }
.fav-address { font-size: 13px; color: #94A3B8; margin: 0 0 12px; display: flex; align-items: center; gap: 4px; }
.fav-price { margin-top: 10px; }
.price-val { font-size: 18px; font-weight: 800; color: #F97316; }
.price-unit { font-size: 11px; color: #94A3B8; margin-left: 2px; }

.fav-unstar-btn {
  width: 32px; height: 32px;
  background: white;
  border: 1px solid #FEF3C7;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: transform 0.2s;
}
.fav-unstar-btn:hover { transform: scale(1.1); }

/* Video List */
.video-modern-grid {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.video-row-card {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: #F8FAFF;
  border-radius: 16px;
  padding: 24px;
  border: 1px solid #E2E8F0;
}

.video-heading { font-size: 17px; font-weight: 700; color: #1E293B; margin: 0 0 10px; }
.video-title-wrap { display: flex; align-items: center; gap: 16px; }

.video-details-bar { display: flex; gap: 16px; }
.v-detail { font-size: 13px; color: #64748B; display: flex; align-items: center; gap: 5px; }
.v-icon { width: 14px; height: 14px; }
.icon-danger { color: #EF4444; }

.status-pill {
  padding: 4px 12px;
  border-radius: 50px;
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
}
.pill-success { background: #D1FAE5; color: #059669; }
.pill-warning { background: #FEF3C7; color: #D97706; }
.pill-danger  { background: #FEE2E2; color: #EF4444; }

.btn-delete-ghost {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  background: transparent;
  border: 1px solid #F1F5F9;
  border-radius: 10px;
  color: #94A3B8;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-delete-ghost:hover { color: #EF4444; border-color: #FEE2E2; background: #FEF3C7; }

/* Empty State */
.panel-empty-state {
  text-align: center;
  padding: 60px 0;
}
.empty-illu { font-size: 48px; margin-bottom: 16px; }
.panel-empty-state p { color: #94A3B8; font-size: 15px; }
.empty-action-btn {
  margin-top: 16px;
  padding: 10px 24px;
  background: #3B82F6;
  color: white;
  border: none;
  border-radius: 10px;
  font-weight: 600;
  cursor: pointer;
}

/* Animations */
.panel-fade-enter-active, .panel-fade-leave-active { transition: all 0.25s ease; }
.panel-fade-enter-from, .panel-fade-leave-to { opacity: 0; transform: translateX(10px); }

@media (max-width: 900px) {
  .workspace-layout { grid-template-columns: 1fr; }
  .form-grid, .password-strength-grid { grid-template-columns: 1fr; }
}
</style>
