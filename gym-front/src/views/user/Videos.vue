<template>
  <div class="videos-page">
    <!-- ===== Cinematic Hero Header ===== -->
    <div class="video-hero">
      <div class="hero-overlay"></div>
      <div class="container hero-container">
        <div class="hero-content">
          <div class="hero-chip">TECHNIQUE & MASTERY</div>
          <h1 class="hero-title">教学视频</h1>
          <p class="hero-subtitle">全方位的运动指导，助你开启从初学者到专家的进阶之路</p>
          
          <div class="hero-actions">
            <div class="search-bubble">
              <el-input
                v-model="queryParams.title"
                placeholder="搜索感兴趣的教学内容..."
                class="hero-search"
                clearable
                @keyup.enter="handleSearch"
              >
                <template #prefix>
                  <el-icon style="cursor: pointer;" @click="handleSearch"><Search /></el-icon>
                </template>
              </el-input>
            </div>
            <button class="hero-upload-btn" @click="handleUpload">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="17 8 12 3 7 8"></polyline><line x1="12" y1="3" x2="12" y2="15"></line></svg>
              <span>上传视频</span>
            </button>
          </div>
        </div>
      </div>
    </div>

    <div class="container main-layout">
      <!-- Category Quick Nav - Bubble Style -->
      <div class="category-strip">
        <div 
          v-for="cat in categories" 
          :key="cat.name" 
          class="category-bubble"
          :class="{ active: activeCategory === cat.name }"
          @click="filterByCategory(cat.name)"
        >
          <div class="bubble-icon" :style="{ background: cat.gradient }">
            {{ cat.emoji }}
          </div>
          <span class="bubble-label">{{ cat.name }}</span>
        </div>
      </div>

      <!-- Video Feed Deck -->
      <div class="video-deck">
        <el-skeleton :rows="5" animated :loading="loadingData">
          <template #default>
            <div v-if="videoList.length > 0" class="video-grid">
              <div 
                v-for="(video, index) in videoList" 
                :key="video.videoId" 
                class="v-card"
                :style="{ animationDelay: (index * 0.1) + 's' }"
                @click="playVideo(video)"
              >
                <div class="v-card-top">
                  <div class="v-cover-box">
                    <img v-if="video.coverUrl" :src="video.coverUrl" class="v-img" />
                    <div v-else class="v-placeholder" :style="{ background: video.gradient }">
                      <span class="v-emoji">{{ video.emoji }}</span>
                    </div>
                  </div>
                  <div class="v-overlay">
                    <div class="v-play-btn">
                      <svg viewBox="0 0 24 24" fill="currentColor"><path d="M8 5v14l11-7z"></path></svg>
                    </div>
                  </div>
                  <div class="v-duration">{{ video.duration }}</div>
                  <div class="v-category-chip">{{ video.category }}</div>
                </div>
                
                <div class="v-card-bottom">
                  <h3 class="v-title">{{ video.title }}</h3>
                  <div class="v-metadata">
                    <div class="v-author">
                      <div class="v-avatar-mini">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                      </div>
                      <span>{{ video.authorName }}</span>
                    </div>
                    <div class="v-stats">
                      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="v-stats-icon"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                      <span>{{ video.views || 0 }}</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            
            <div v-else class="v-empty">
              <div class="v-empty-icon">🎥</div>
              <h3>暂无相关视频</h3>
              <p>可以尝试切换分类或搜索其他内容</p>
            </div>
          </template>
        </el-skeleton>
      </div>

      <!-- Pagination -->
      <div class="v-pagination" v-show="total > 0">
        <el-pagination
          background
          layout="total, sizes, prev, pager, next, jumper"
          v-model:current-page="queryParams.pageNum"
          v-model:page-size="queryParams.pageSize"
          :page-sizes="[12, 24, 36, 48]"
          :total="total"
          @size-change="handleSizeChange"
          @current-change="handlePageChange"
        />
      </div>
    </div>

    <!-- Video Player - Premium Mode -->
    <el-dialog 
      v-model="playerVisible" 
      :title="null"
      width="1000px" 
      destroy-on-close 
      align-center 
      class="premium-player-dialog"
    >
      <div class="cinema-player" v-if="currentVideo">
        <video 
          controls 
          autoplay 
          class="v-source"
          :src="currentVideo.videoUrl"
        ></video>
      </div>
      <div class="cinema-info" v-if="currentVideo">
        <div class="cinema-header">
          <h2 class="cinema-title">{{ currentVideo.title }}</h2>
          <div class="cinema-meta">
            <span>{{ currentVideo.category }}</span>
            <span class="dot">•</span>
            <span>{{ currentVideo.views }} 次播放</span>
            <span class="dot">•</span>
            <span>发布者: {{ currentVideo.authorName }}</span>
          </div>
        </div>
        <p class="cinema-desc">{{ currentVideo.description }}</p>
      </div>
    </el-dialog>

    <!-- Upload - Refined Experience -->
    <el-dialog 
      v-model="uploadVisible" 
      title="分享教学心得" 
      width="640px" 
      destroy-on-close 
      align-center
      class="premium-upload-dialog"
    >
      <el-form :model="uploadForm" :rules="uploadRules" ref="uploadFormRef" label-position="top">
        <div class="form-row">
          <el-form-item label="视频标题" prop="title" class="flex-2">
            <el-input v-model="uploadForm.title" placeholder="给视频起个亮眼的标题"></el-input>
          </el-form-item>
          <el-form-item label="所属分类" prop="category" class="flex-1">
            <el-select v-model="uploadForm.category" placeholder="选择类型" class="w-full">
              <el-option 
                v-for="cat in categories.filter(c => c.name !== '全部')" 
                :key="cat.name" 
                :label="cat.name" 
                :value="cat.name"
              ></el-option>
            </el-select>
          </el-form-item>
        </div>

        <el-form-item label="心得简介" prop="description">
          <el-input type="textarea" :rows="3" v-model="uploadForm.description" placeholder="简单介绍一下视频内容吧..."></el-input>
        </el-form-item>

        <el-form-item label="资源文件" prop="videoUrl">
          <div class="custom-uploader">
            <el-upload
              drag
              action="#"
              :auto-upload="false"
              :show-file-list="true"
              :limit="1"
              :on-change="handleVideoChange"
              :on-remove="handleVideoRemove"
              accept="video/mp4,video/avi,video/quicktime"
              class="v-drag-area"
            >
              <div class="drag-placeholder">
                <div class="upload-pulse">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="3" width="20" height="14" rx="2" ry="2"></rect><polygon points="8 21 12 17 16 21"></polygon><line x1="12" y1="17" x2="12" y2="21"></line></svg>
                </div>
                <div class="drag-text">
                  点击或拖拽视频文件至此
                  <span>支持 MP4, AVI, MOV (最大 50MB)</span>
                </div>
              </div>
            </el-upload>
            
            <transition name="preview">
              <div v-if="generatedCover" class="upload-preview-box">
                <div class="preview-thumb">
                  <img :src="generatedCover" />
                  <div class="preview-duration">{{ generatedDuration }}</div>
                </div>
                <div class="preview-info">
                  <div class="p-status">✔ 封面已就绪</div>
                  <div class="p-msg">已成功提取视频帧作为展示封面</div>
                </div>
              </div>
            </transition>
          </div>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="upload-footer">
          <button class="btn-cancel" @click="uploadVisible = false">取消</button>
          <button class="btn-primary" :disabled="uploading" @click="submitUpload">
            <span v-if="!uploading">立即上传</span>
            <span v-else class="loader-v">正在发布...</span>
          </button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { Search } from '@element-plus/icons-vue'
import { listPublishVideo, viewVideo, uploadVideo } from '@/api/gym/video'
import { getToken } from '@/utils/auth'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useRouter, useRoute } from 'vue-router'
import request from '@/utils/request'
import { isRelogin } from '@/utils/request'
import { parseTime } from "@/utils/ruoyi"

const router = useRouter()
const route = useRoute()

// Logic State
const loadingData = ref(false)
const activeCategory = ref('全部')
const playerVisible = ref(false)
const currentVideo = ref(null)
const videoList = ref([])
const total = ref(0)

const queryParams = ref({
  title: '',
  category: '',
  pageNum: 1,
  pageSize: 12
})

const categories = [
  { name: '全部', emoji: '✨', gradient: 'linear-gradient(135deg, #1E293B, #0F172A)' },
  { name: '羽毛球', emoji: '🏸', gradient: 'linear-gradient(135deg, #3B82F6, #1D4ED8)' },
  { name: '篮球', emoji: '🏀', gradient: 'linear-gradient(135deg, #F97316, #C2410C)' },
  { name: '网球', emoji: '🎾', gradient: 'linear-gradient(135deg, #84CC16, #4D7C0F)' },
  { name: '足球', emoji: '⚽', gradient: 'linear-gradient(135deg, #10B981, #047857)' },
  { name: '乒乓球', emoji: '🏓', gradient: 'linear-gradient(135deg, #EF4444, #B91C1C)' },
  { name: '游泳', emoji: '🏊', gradient: 'linear-gradient(135deg, #06B6D4, #0891B2)' },
]

// Helper: Format media URL (MinIO proxy or local profile)
const formatMediaUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http') || url.startsWith('//') || url.startsWith('data:')) return url
  
  const baseUrl = import.meta.env.VITE_APP_BASE_API || ''
  
  if (url.includes(':9000/gym-sys/')) {
    const fileName = url.substring(url.lastIndexOf('/') + 1)
    return baseUrl + '/common/display/minio?name=' + fileName
  }
  
  if (url.startsWith('/profile')) {
    return baseUrl + url
  }
  
  return baseUrl + (url.startsWith('/') ? '' : '/') + url
}

// Handlers
onMounted(loadVideos)

async function loadVideos() {
  loadingData.value = true
  try {
    const res = await listPublishVideo(queryParams.value)
    total.value = res.total || 0
    videoList.value = res.rows.map(v => {
      const cat = categories.find(c => c.name === v.category)
      return {
        ...v,
        videoUrl: formatMediaUrl(v.videoUrl),
        coverUrl: formatMediaUrl(v.coverUrl),
        emoji: cat ? cat.emoji : '▶',
        gradient: cat ? cat.gradient : 'linear-gradient(135deg, #475569, #1E293B)',
        duration: v.duration || '00:00'
      }
    })
  } catch(e) {
    console.error(e)
  } finally {
    loadingData.value = false
  }
}

const handleSearch = () => {
  queryParams.value.pageNum = 1
  loadVideos()
}

const filterByCategory = (name) => {
  activeCategory.value = name
  queryParams.value.pageNum = 1
  queryParams.value.category = (name === '全部') ? '' : name
  loadVideos()
}

const handleSizeChange = (val) => {
  queryParams.value.pageSize = val
  loadVideos()
}

const handlePageChange = (val) => {
  queryParams.value.pageNum = val
  loadVideos()
}

const playVideo = (video) => {
  currentVideo.value = video
  playerVisible.value = true
  viewVideo(video.videoId).then(() => {
    video.views = (video.views || 0) + 1
  })
}

// Upload State
const uploadVisible = ref(false)
const uploading = ref(false)
const uploadFormRef = ref(null)
const rawVideoFile = ref(null)
const generatedCover = ref('')
const generatedDuration = ref('')

const uploadForm = ref({
  title: '', category: '', description: '',
  videoUrl: '', coverUrl: '', duration: ''
})

const uploadRules = {
  title: [{ required: true, message: '请填写标题', trigger: 'blur' }],
  category: [{ required: true, message: '请选择分类', trigger: 'change' }]
}

const handleUpload = () => {
  if (!getToken()) {
    isRelogin.show = true
    ElMessageBox.confirm('登录后即可开启你的教学之路', '欢迎回来', { 
      confirmButtonText: '立即登录', cancelButtonText: '稍后再说', type: 'info' 
    }).then(() => {
      isRelogin.show = false
      router.push(`/login?redirect=${route.fullPath}`)
    }).catch(() => (isRelogin.show = false))
    return
  }
  uploadForm.value = { title: '', category: '', description: '', videoUrl: '', coverUrl: '', duration: '' }
  handleVideoRemove()
  uploadVisible.value = true
}

const handleVideoChange = (file) => {
  if (file.size / 1024 / 1024 > 50) {
    ElMessage.error('视频大小不能超过 50MB')
    return
  }
  rawVideoFile.value = file.raw
  const url = URL.createObjectURL(file.raw)
  const video = document.createElement('video')
  video.src = url
  video.onloadedmetadata = () => {
    const s = Math.floor(video.duration)
    generatedDuration.value = `${Math.floor(s/60).toString().padStart(2,'0')}:${(s%60).toString().padStart(2,'0')}`
    video.currentTime = Math.min(1, video.duration)
  }
  video.onseeked = () => {
    const canvas = document.createElement('canvas')
    canvas.width = video.videoWidth; canvas.height = video.videoHeight
    canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height)
    generatedCover.value = canvas.toDataURL('image/jpeg', 0.8)
    URL.revokeObjectURL(url)
  }
}

const handleVideoRemove = () => {
  rawVideoFile.value = null; generatedCover.value = ''; generatedDuration.value = ''
}

const submitUpload = () => {
  uploadFormRef.value.validate(valid => {
    if (!valid || !rawVideoFile.value) {
      if (!rawVideoFile.value) ElMessage.warning('请选择视频文件')
      return
    }
    uploading.value = true
    const uploadCore = (file, name) => {
      const fd = new FormData(); fd.append('file', file, name)
      return request({
        url: '/gym/video/uploadMedia', method: 'post', data: fd,
        headers: { 'Content-Type': 'multipart/form-data', 'Authorization': 'Bearer ' + getToken(), repeatSubmit: false }
      }).then(res => res.url)
    }

    let cBlob = null
    if (generatedCover.value) {
      const bstr = atob(generatedCover.value.split(',')[1])
      let n = bstr.length, u8 = new Uint8Array(n)
      while(n--) u8[n] = bstr.charCodeAt(n)
      cBlob = new Blob([u8], {type:'image/jpeg'})
    }

    const p = [uploadCore(rawVideoFile.value, rawVideoFile.value.name)]
    if (cBlob) p.push(uploadCore(cBlob, 'cover.jpg'))

    Promise.all(p).then(u => {
      uploadForm.value.videoUrl = u[0]
      uploadForm.value.coverUrl = u[1] || ''
      uploadForm.value.duration = generatedDuration.value
      return uploadVideo(uploadForm.value)
    }).then(() => {
      ElMessage.success('发布请求已提交，待审核后即可呈现给全国健身者！')
      uploadVisible.value = false
    }).catch(e => ElMessage.error(e.message || '发布失败')).finally(() => (uploading.value = false))
  })
}
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Barlow:wght@400;500;600;700;800&family=Barlow+Condensed:wght@800&display=swap');

.videos-page {
  background-color: #F8FAFF;
  min-height: 100vh;
  font-family: 'Barlow', 'PingFang SC', sans-serif;
  color: #0F172A;
}

.container { max-width: 1400px; margin: 0 auto; padding: 0 40px; }

/* ===== Hero Section ===== */
.video-hero {
  height: 480px;
  background-color: #0F172A;
  background-image: url('https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&q=80');
  background-size: cover;
  background-position: center;
  position: relative;
  display: flex;
  align-items: center;
}

.hero-overlay {
  position: absolute;
  top: 0; left: 0; width: 100%; height: 100%;
  background: linear-gradient(to right, rgba(15, 23, 42, 0.95) 0%, rgba(15, 23, 42, 0.4) 100%);
}

.hero-container { position: relative; z-index: 5; }

.hero-chip {
  color: #3B82F6;
  font-size: 14px;
  font-weight: 800;
  letter-spacing: 4px;
  margin-bottom: 20px;
}

.hero-title {
  font-family: 'Barlow Condensed', sans-serif;
  font-size: 72px;
  font-weight: 800;
  color: white;
  margin: 0 0 20px;
  line-height: 1;
}

.hero-subtitle {
  font-size: 20px;
  color: #94A3B8;
  max-width: 540px;
  line-height: 1.6;
  margin-bottom: 40px;
}

.hero-actions { display: flex; gap: 20px; align-items: center; }

.search-bubble {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(12px);
  border-radius: 16px;
  padding: 4px;
  width: 400px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.hero-search :deep(.el-input__wrapper) {
  background: transparent;
  box-shadow: none;
  height: 48px;
}
.hero-search :deep(input) { color: white; }
.hero-search :deep(.el-input__prefix-inner) { color: #94A3B8; }

.hero-upload-btn {
  height: 58px;
  padding: 0 32px;
  background: #3B82F6;
  color: white;
  border: none;
  border-radius: 16px;
  font-weight: 700;
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
  transition: all 0.3s;
}
.hero-upload-btn:hover { background: #2563EB; transform: translateY(-2px); box-shadow: 0 10px 25px rgba(59, 130, 246, 0.4); }
.hero-upload-btn svg { width: 20px; height: 20px; }

/* ===== Category Nav ===== */
.main-layout { margin-top: -60px; position: relative; z-index: 10; }

.category-strip {
  background: white;
  padding: 24px;
  border-radius: 24px;
  box-shadow: 0 20px 40px rgba(0,0,0,0.06);
  display: flex;
  justify-content: center;
  gap: 16px;
  margin-bottom: 48px;
}

.category-bubble {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 20px;
  border-radius: 16px;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  border: 1px solid transparent;
}

.bubble-icon {
  width: 44px; height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center; justify-content: center;
  font-size: 20px;
  box-shadow: 0 4px 10px rgba(0,0,0,0.1);
}

.bubble-label { font-size: 15px; font-weight: 700; color: #64748B; }

.category-bubble:hover { background: #F8FAFF; transform: translateY(-2px); }
.category-bubble.active {
  background: #F1F5F9;
  border-color: #E2E8F0;
}
.category-bubble.active .bubble-label { color: #0F172A; }

/* ===== Video Deck ===== */
.video-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 32px;
}

.v-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  cursor: pointer;
  transition: all 0.4s cubic-bezier(0.19, 1, 0.22, 1);
  animation: v-slide-in 0.6s ease both;
  border: 1px solid #F1F5F9;
}

@keyframes v-slide-in { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }

.v-card:hover { transform: translateY(-10px); box-shadow: 0 30px 60px rgba(15,23,42,0.1); border-color: #3B82F6; }

.v-card-top { position: relative; height: 180px; overflow: hidden; }

.v-cover-box { width: 100%; height: 100%; }
.v-img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.6s; }
.v-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; }
.v-emoji { font-size: 54px; }

.v-card:hover .v-img { transform: scale(1.1); }

.v-overlay {
  position: absolute;
  top: 0; left: 0; width: 100%; height: 100%;
  background: rgba(0,0,0,0.2);
  display: flex; align-items: center; justify-content: center;
  opacity: 0; transition: opacity 0.3s;
}
.v-card:hover .v-overlay { opacity: 1; }

.v-play-btn {
  width: 56px; height: 56px;
  background: white; color: #0F172A;
  border-radius: 50%;
  display: flex; align-items: center; justify-content: center;
  transform: scale(0.8); transition: transform 0.3s;
}
.v-card:hover .v-play-btn { transform: scale(1); }
.v-play-btn svg { width: 28px; height: 28px; margin-left: 4px; }

.v-duration {
  position: absolute;
  bottom: 12px; right: 12px;
  background: rgba(0,0,0,0.7); backdrop-filter: blur(4px);
  color: white; font-size: 11px; font-weight: 700;
  padding: 4px 8px; border-radius: 6px;
}

.v-category-chip {
  position: absolute;
  top: 12px; left: 12px;
  background: rgba(255,255,255,0.9);
  color: #0F172A; font-size: 10px; font-weight: 800;
  padding: 4px 10px; border-radius: 50px;
  text-transform: uppercase;
}

.v-card-bottom { padding: 20px; }
.v-title {
  font-size: 17px; font-weight: 700;
  margin: 0 0 16px; line-height: 1.4;
  height: 48px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;
}

.v-metadata { display: flex; justify-content: space-between; align-items: center; }
.v-author { display: flex; align-items: center; gap: 8px; font-size: 13px; color: #64748B; font-weight: 600; }
.v-avatar-mini {
  width: 24px; height: 24px; background: #F1F5F9; border-radius: 50%;
  display: flex; align-items: center; justify-content: center; color: #94A3B8;
}
.v-avatar-mini svg { width: 14px; }

.v-stats { display: flex; align-items: center; gap: 4px; font-size: 12px; color: #94A3B8; }
.v-stats-icon { width: 14px; }

/* Empty State */
.v-empty { text-align: center; padding: 100px 0; }
.v-empty-icon { font-size: 64px; margin-bottom: 24px; }

/* Pagination */
.v-pagination { margin-top: 64px; display: flex; justify-content: center; }

/* ===== Premium Player ===== */
:deep(.premium-player-dialog) { border-radius: 32px; overflow: hidden; background: #0F172A; border: 1px solid rgba(255,255,255,0.1); }
:deep(.premium-player-dialog .el-dialog__header) { display: none; }
:deep(.premium-player-dialog .el-dialog__body) { padding: 0; }

.cinema-player { width: 100%; aspect-ratio: 16/9; background: black; }
.v-source { width: 100%; height: 100%; outline: none; }

.cinema-info { padding: 40px; background: white; border-radius: 32px 32px 0 0; margin-top: -32px; position: relative; }
.cinema-title { font-size: 28px; font-weight: 800; margin: 0 0 12px; }
.cinema-meta { display: flex; align-items: center; gap: 12px; color: #64748B; font-size: 14px; font-weight: 600; margin-bottom: 24px; }
.dot { font-weight: 900; }
.cinema-desc { font-size: 16px; line-height: 1.8; color: #475569; }

/* ===== Premium Upload ===== */
:deep(.premium-upload-dialog) { border-radius: 24px; }
:deep(.premium-upload-dialog .el-dialog__header) { padding: 32px 32px 0; }
:deep(.premium-upload-dialog .el-dialog__title) { font-weight: 800; font-size: 20px; }

.form-row { display: flex; gap: 20px; }
.flex-1 { flex: 1; }
.flex-2 { flex: 2; }
.w-full { width: 100%; }

.custom-uploader { display: flex; flex-direction: column; gap: 20px; width: 100%; }
.v-drag-area :deep(.el-upload-dragger) { border: 2px dashed #E2E8F0; border-radius: 20px; background: #F8FAFF; transition: all 0.2s; padding: 40px; }
.v-drag-area :deep(.el-upload-dragger:hover) { border-color: #3B82F6; background: #EFF6FF; }

.drag-placeholder { text-align: center; }
.upload-pulse {
  width: 64px; height: 64px; background: white; color: #3B82F6;
  border-radius: 20px; display: flex; align-items: center; justify-content: center;
  margin: 0 auto 16px; box-shadow: 0 8px 20px rgba(59,130,246,0.1);
}
.upload-pulse svg { width: 28px; }

.drag-text { font-size: 15px; font-weight: 700; }
.drag-text span { display: block; font-size: 12px; font-weight: 500; color: #94A3B8; margin-top: 4px; }

.upload-preview-box {
  background: #F1F5F9; padding: 16px; border-radius: 16px;
  display: flex; gap: 16px; align-items: center;
}
.preview-thumb { position: relative; width: 120px; height: 68px; border-radius: 10px; overflow: hidden; flex-shrink: 0; }
.preview-thumb img { width: 100%; height: 100%; object-fit: cover; }
.preview-duration { position: absolute; bottom: 4px; right: 4px; background: rgba(0,0,0,0.8); color: white; font-size: 10px; padding: 2px 6px; border-radius: 4px; }

.p-status { font-size: 13px; font-weight: 800; color: #10B981; margin-bottom: 4px; }
.p-msg { font-size: 12px; color: #64748B; }

.upload-footer { display: flex; justify-content: flex-end; gap: 12px; }
.btn-cancel { padding: 12px 24px; border: none; background: #F1F5F9; border-radius: 12px; font-weight: 700; color: #64748B; cursor: pointer; }
.btn-primary { padding: 12px 40px; background: #1E3A8A; color: white; border: none; border-radius: 12px; font-weight: 700; cursor: pointer; }
.btn-primary:disabled { opacity: 0.6; cursor: not-allowed; }

@media (max-width: 768px) {
  .hero-title { font-size: 40px; }
  .hero-actions { flex-direction: column; align-items: stretch; }
  .search-bubble { width: 100%; }
  .video-hero { height: auto; padding: 100px 0 120px; }
  .category-strip { overflow-x: auto; justify-content: flex-start; }
}
</style>
