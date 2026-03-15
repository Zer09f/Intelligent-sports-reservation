<template>
  <div class="home-container">

    <!-- ===== Hero Banner ===== -->
    <div class="banner-section">
      <el-carousel trigger="click" height="500px" class="main-carousel" :interval="5000" arrow="hover">
        <el-carousel-item v-for="item in banners" :key="item.id">
          <div class="banner-content"
            :style="item.imageUrl
              ? { backgroundImage: `url(${item.imageUrl})`, backgroundSize: 'cover', backgroundPosition: 'center' }
              : { background: item.bg }">
            <div class="banner-overlay"></div>
            <div class="banner-inner">
              <span class="banner-badge" v-if="item.badge">{{ item.badge }}</span>
              <h1 class="banner-title" v-if="item.title">{{ item.title }}</h1>
              <p class="banner-subtitle" v-if="item.subtitle">{{ item.subtitle }}</p>
              <button class="banner-cta" v-if="item.linkUrl" @click="handleBannerClick(item.linkUrl)">
                了解更多
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" class="cta-arrow"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/></svg>
              </button>
            </div>
          </div>
        </el-carousel-item>
      </el-carousel>
    </div>

    <!-- ===== Content Area ===== -->
    <div class="content-wrapper">

      <!-- Notice Bar -->
      <div class="notice-bar" v-if="noticeList && noticeList.length > 0">
        <div class="notice-pulse"></div>
        <svg class="notice-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0"/></svg>
        <div class="notice-text-wrap">
          <transition name="notice-slide" mode="out-in">
            <span :key="currentNoticeIdx" class="notice-text">
              {{ noticeList[currentNoticeIdx].noticeType === '1' ? '系统通知' : '系统公告' }}：{{ noticeList[currentNoticeIdx].noticeTitle }}
            </span>
          </transition>
        </div>
        <button class="notice-more-btn" @click="viewNoticeDetail(noticeList[currentNoticeIdx])">查看详情</button>
      </div>

      <!-- Announcement Detail Dialog -->
      <el-dialog v-model="noticeDialogVisible" :title="currentNotice.noticeTitle" width="600px" append-to-body class="premium-notice-dialog">
        <div v-if="currentNotice" class="notice-detail-info">
          <div class="notice-meta">
            <span>{{ currentNotice.createTime }}</span>
            <span>发布者：{{ currentNotice.createBy || '管理员' }}</span>
          </div>
          
          <div class="notice-detail-body">
            <!-- Hero Image extracted from content -->
            <div v-if="extractedNoticeImages.length > 0" class="notice-hero mb20">
              <el-image 
                :src="extractedNoticeImages[0]" 
                fit="cover" 
                class="notice-hero-img"
                :preview-src-list="extractedNoticeImages"
                preview-teleported
              />
            </div>

            <!-- Content without images -->
            <div class="notice-text-body" v-html="cleanedNoticeContent"></div>

            <!-- Simple Gallery for extra images -->
            <div v-if="extractedNoticeImages.length > 1" class="notice-gallery mt20">
              <div class="gallery-label">相关图片</div>
              <div class="gallery-flex">
                <div v-for="(img, idx) in extractedNoticeImages.slice(1)" :key="idx" class="gallery-box">
                   <el-image :src="img" fit="cover" :preview-src-list="extractedNoticeImages" :initial-index="idx+1" preview-teleported />
                </div>
              </div>
            </div>
          </div>
        </div>
        <template #footer>
          <el-button round class="btn-notice-close" @click="noticeDialogVisible = false">了解了</el-button>
        </template>
      </el-dialog>

      <!-- ===== Category Navigation ===== -->
      <div class="category-section">
        <div class="category-scroll">
          <button
            v-for="cat in categories"
            :key="cat.id"
            class="category-pill"
            :class="{ 'category-pill-active': (cat.id === null ? activeCategory === '全部' : activeCategory === cat.id) }"
            @click="filterByCategory(cat)"
          >
            <span class="cat-emoji">{{ cat.emoji }}</span>
            <span>{{ cat.name }}</span>
          </button>
        </div>
      </div>

      <!-- ===== Search Bar ===== -->
      <div class="search-section">
        <div class="search-box">
          <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input
            v-model="searchKeyword"
            type="text"
            placeholder="搜索场馆名称、地址或运动类型…"
            class="search-input"
            @keyup.enter="handleSearch"
          />
          <button v-if="searchKeyword" class="search-clear" @click="() => { searchKeyword = ''; handleSearch() }">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
          </button>
          <button class="search-btn" @click="handleSearch">搜索</button>
        </div>
      </div>

      <!-- ===== Section Header ===== -->
      <div class="section-header">
        <div>
          <h2 class="section-title">热门场馆</h2>
          <p class="section-desc">精选优质运动场馆，开启健康生活</p>
        </div>
        <div class="result-count" v-if="total > 0">共 {{ total }} 个场馆</div>
      </div>

      <!-- ===== Venue Grid ===== -->
      <template v-if="venues && venues.length > 0">
        <div class="venue-grid">
          <div
            class="venue-card"
            v-for="venue in venues"
            :key="venue.id"
            @click="$router.push('/user/venue/' + venue.id)"
          >
            <!-- Card Image -->
            <div class="card-image">
              <div class="status-chip" :class="venue.status === 'Open' ? 'chip-open' : 'chip-closed'">
                <span class="status-dot"></span>
                {{ venue.status === 'Open' ? '营业中' : '休息中' }}
              </div>
              <div v-if="venue.cover" class="cover-img" :style="{ backgroundImage: 'url(' + venue.cover + ')' }"></div>
              <div v-else class="placeholder-img" :style="{ background: venue.gradient }">
                <span class="venue-sport-emoji">{{ venue.emoji }}</span>
                <span class="venue-img-name">{{ venue.name }}</span>
              </div>
            </div>

            <!-- Card Body -->
            <div class="card-body">
              <div class="card-title-row">
                <h3 class="venue-name">{{ venue.name }}</h3>
                <div class="rating-badge">
                  <svg viewBox="0 0 24 24" fill="#F59E0B" class="star-icon"><polygon points="12,2 15.09,8.26 22,9.27 17,14.14 18.18,21.02 12,17.77 5.82,21.02 7,14.14 2,9.27 8.91,8.26"/></svg>
                  <span>{{ venue.rating }}</span>
                </div>
              </div>

              <p class="venue-addr">
                <svg class="addr-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/><circle cx="12" cy="10" r="3"/></svg>
                {{ venue.address }}
              </p>

              <div class="tag-list">
                <span v-for="tag in venue.tags.slice(0, 3)" :key="tag" class="tag-chip">{{ tag }}</span>
              </div>

              <div class="card-footer">
                <div class="price-block">
                  <span class="price-symbol">¥</span>
                  <span class="price-num">{{ venue.price }}</span>
                  <span class="price-unit">/时起</span>
                </div>
                <button class="book-btn">立即预订</button>
              </div>
            </div>
          </div>
        </div>

        <!-- Pagination -->
        <div class="pagination-wrap" v-show="total > 0">
          <el-pagination
            background
            layout="total, sizes, prev, pager, next, jumper"
            v-model:current-page="queryParams.pageNum"
            v-model:page-size="queryParams.pageSize"
            :page-sizes="[8, 16, 24, 32]"
            :total="total"
            @size-change="handleSizeChange"
            @current-change="handlePageChange"
          />
        </div>
      </template>

      <div v-else class="empty-state">
        <svg viewBox="0 0 96 96" class="empty-icon" fill="none">
          <circle cx="48" cy="48" r="40" fill="#EFF6FF"/>
          <path d="M32 60c0-8.837 7.163-16 16-16s16 7.163 16 16" stroke="#3B82F6" stroke-width="3" stroke-linecap="round"/>
          <circle cx="40" cy="42" r="3" fill="#3B82F6"/>
          <circle cx="56" cy="42" r="3" fill="#3B82F6"/>
        </svg>
        <h3 class="empty-title">未找到匹配的场馆</h3>
        <p class="empty-desc">尝试其他关键词，或浏览全部场馆</p>
        <button class="empty-reset" @click="() => { searchKeyword = ''; activeCategory = '全部'; queryParams.sportTypeId = null; loadVenueList(); }">浏览全部场馆</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { listAnnouncement } from '@/api/gym/announcement'
import { listVenue } from '@/api/gym/venue'
import { getActiveBanners } from '@/api/gym/banner'
import { listSportType } from '@/api/gym/sportType'

const bannerGradients = [
  'linear-gradient(135deg, #0f172a 0%, #1e3a8a 40%, #3b82f6 100%)',
  'linear-gradient(135deg, #022c22 0%, #065f46 40%, #10b981 100%)',
  'linear-gradient(135deg, #431407 0%, #92400e 40%, #f59e0b 100%)',
]
const venueGradients = [
  'linear-gradient(145deg, #1e40af, #3b82f6)',
  'linear-gradient(145deg, #92400e, #f59e0b)',
  'linear-gradient(145deg, #065f46, #10b981)',
  'linear-gradient(145deg, #312e81, #6366f1)',
  'linear-gradient(145deg, #831843, #ec4899)',
  'linear-gradient(145deg, #155e75, #06b6d4)',
]
const venueEmojis = ['🏸', '🏀', '🎾', '⚽', '🏓', '🏊', '🥊', '🤸']
const categoryGradients = [
  'linear-gradient(135deg, #dbeafe, #bfdbfe)',
  'linear-gradient(135deg, #fef3c7, #fde68a)',
  'linear-gradient(135deg, #d1fae5, #a7f3d0)',
  'linear-gradient(135deg, #e0e7ff, #c7d2fe)',
  'linear-gradient(135deg, #fce7f3, #fbcfe8)',
  'linear-gradient(135deg, #cffafe, #a5f3fc)',
]

const banners = ref([])
const venues = ref([])
const total = ref(0)
const activeCategory = ref('全部')
const searchKeyword = ref('')
const noticeList = ref([])
const currentNoticeIdx = ref(0)
const noticeDialogVisible = ref(false)
const currentNotice = ref({})
const extractedNoticeImages = ref([])
const cleanedNoticeContent = ref('')
const categories = ref([{ id: null, name: '全部', emoji: '🌟', gradient: 'linear-gradient(135deg, #f3e8ff, #d8b4fe)' }])
const queryParams = ref({ venueName: '', sportTypeId: null, pageNum: 1, pageSize: 8 })
 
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

let socket = null
let noticeTimer = null

function initWebSocket() {
  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  const url = `${protocol}//${window.location.host}/websocket/notice`
  socket = new WebSocket(url)
  socket.onmessage = (event) => {
    if (event.data === 'refresh_notice') loadNotices()
    else if (event.data === 'refresh_venue') loadVenueList()
  }
  socket.onclose = () => {}
  socket.onerror = (err) => console.error('WebSocket error:', err)
}

onMounted(() => {
  loadHomeData()
  loadCategories()
  loadVenueList()
  loadNotices()
  initWebSocket()
  noticeTimer = setInterval(() => {
    if (noticeList.value.length > 1)
      currentNoticeIdx.value = (currentNoticeIdx.value + 1) % noticeList.value.length
  }, 5000)
})

onUnmounted(() => {
  if (socket) socket.close()
  if (noticeTimer) clearInterval(noticeTimer)
})

async function loadNotices() {
  try {
    const res = await listAnnouncement({ status: '0' })
    noticeList.value = (res.rows && res.rows.length > 0) ? res.rows : []
    currentNoticeIdx.value = 0
  } catch { noticeList.value = [] }
}

function viewNoticeDetail(notice) {
  // 处理内容：提取图片
  let content = notice.noticeContent || ''
  const images = []
  
  // 转换路径 (兼容旧逻辑)
  const baseUrl = import.meta.env.VITE_APP_BASE_API || ''
  content = content.replace(/src\s*=\s*(['"])([^'"]+)\1/g, (match, quote, src) => {
    let newSrc = src
    if (src.includes(':9000/gym-sys/')) {
        const fileName = src.substring(src.lastIndexOf('/') + 1)
        newSrc = baseUrl + '/common/display/minio?name=' + fileName
    } else if (newSrc.startsWith('/profile')) {
        newSrc = baseUrl + newSrc
    }
    return `src=${quote}${newSrc}${quote}`
  })

  // 提取图片并清理 HTML
  const imgRegex = /<img [^>]*src=["']([^"']+)["'][^>]*>/gi
  let match
  while ((match = imgRegex.exec(content)) !== null) {
    images.push(match[1])
  }
  
  extractedNoticeImages.value = images
  cleanedNoticeContent.value = content.replace(/<img [^>]*>/gi, '')
  currentNotice.value = notice
  noticeDialogVisible.value = true
}

async function loadCategories() {
  try {
    const res = await listSportType()
    if (res.data) {
      categories.value = [
        { id: null, name: '全部', emoji: '🌟', gradient: 'linear-gradient(135deg, #f3e8ff, #d8b4fe)' },
        ...res.data.map((item, index) => ({
          id: item.sportTypeId,
          name: item.typeName,
          emoji: venueEmojis[index % venueEmojis.length],
          gradient: categoryGradients[index % categoryGradients.length]
        }))
      ]
    }
  } catch {}
}

async function loadHomeData() {
  try {
    const res = await getActiveBanners()
    if (res.data && res.data.length > 0) {
      banners.value = res.data.map((b, i) => ({
        id: b.bannerId, badge: '', title: b.bannerTitle, subtitle: '',
        imageUrl: formatMediaUrl(b.imageUrl), linkUrl: b.linkUrl, bg: bannerGradients[i % bannerGradients.length],
      }))
    } else {
      banners.value = [{ id: -1, title: '运动，让生活更美好', subtitle: '发现身边的优质运动场馆', bg: bannerGradients[0] }]
    }
  } catch {}
}

function handleBannerClick(url) {
  if (!url) return
  url.startsWith('http') ? window.open(url, '_blank') : (window.location.href = url)
}

async function loadVenueList() {
  try {
    const res = await listVenue(queryParams.value)
    if (res.rows) {
      total.value = res.total || 0
      venues.value = res.rows.map((v, i) => {
        const images = v.images ? v.images.split(',').filter(x => x && x.trim()) : []
        return {
          id: v.venueId, name: v.venueName, price: v.minPrice || '--',
          rating: v.avgRating || '4.8', status: v.status === '0' ? 'Open' : 'Closed',
          address: v.address || '地址暂无', tags: v.tags ? v.tags.split(',') : [],
          emoji: venueEmojis[i % venueEmojis.length], gradient: venueGradients[i % venueGradients.length],
          cover: images.length > 0 ? formatMediaUrl(images[0]) : ''
        }
      })
    }
  } catch {}
}

const handleSizeChange = (val) => {
  queryParams.value.pageSize = val
  queryParams.value.pageNum = 1
  loadVenueList()
}
const handlePageChange = (val) => { queryParams.value.pageNum = val; loadVenueList() }
const handleSearch = () => {
  activeCategory.value = '全部'
  queryParams.value.sportTypeId = null
  queryParams.value.venueName = searchKeyword.value
  queryParams.value.pageNum = 1
  loadVenueList()
}
const filterByCategory = (cat) => {
  activeCategory.value = cat.id === null ? '全部' : cat.id
  searchKeyword.value = ''
  queryParams.value.venueName = ''
  queryParams.value.sportTypeId = cat.id
  queryParams.value.pageNum = 1
  loadVenueList()
}
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700;800&family=Barlow:wght@300;400;500;600;700&display=swap');

/* ===== Page ===== */
.home-container {
  background: #F8FAFF;
  min-height: 100vh;
  font-family: 'Barlow', 'PingFang SC', sans-serif;
}

/* ===== Banner ===== */
.banner-section { width: 100%; }

.main-carousel :deep(.el-carousel__container) { border-radius: 0; }
.main-carousel :deep(.el-carousel__indicators) { bottom: 28px; }
.main-carousel :deep(.el-carousel__button) {
  width: 28px; height: 4px; border-radius: 2px; opacity: 0.4; background: #fff;
}
.main-carousel :deep(.is-active .el-carousel__button) { width: 52px; opacity: 1; }

.banner-content {
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 48px;
  position: relative;
  overflow: hidden;
}

.banner-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(to bottom, rgba(0,0,0,0.2), rgba(0,0,0,0.5));
}

.banner-inner {
  position: relative;
  z-index: 2;
  max-width: 700px;
}

.banner-badge {
  display: inline-block;
  padding: 6px 18px;
  background: rgba(255,255,255,0.15);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255,255,255,0.3);
  border-radius: 50px;
  color: #fff;
  font-size: 13px;
  font-weight: 600;
  margin-bottom: 20px;
  letter-spacing: 1px;
}

.banner-title {
  font-family: 'Barlow Condensed', 'PingFang SC', sans-serif;
  font-size: 56px;
  font-weight: 800;
  margin: 0 0 16px;
  color: #fff;
  line-height: 1.1;
  letter-spacing: 1px;
  text-shadow: 0 2px 20px rgba(0,0,0,0.3);
}

.banner-subtitle {
  font-size: 18px;
  color: rgba(255,255,255,0.88);
  margin: 0 0 36px;
  font-weight: 300;
  line-height: 1.6;
}

.banner-cta {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  padding: 14px 36px;
  background: #F97316;
  color: #fff;
  border: none;
  border-radius: 50px;
  font-size: 16px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.25s ease;
  font-family: inherit;
  letter-spacing: 0.5px;
}

.banner-cta:hover {
  background: #ea6c00;
  transform: translateY(-3px);
  box-shadow: 0 12px 32px rgba(249, 115, 22, 0.45);
}

.cta-arrow { width: 18px; height: 18px; }

/* ===== Content ===== */
.content-wrapper {
  max-width: 1280px;
  margin: 0 auto;
  padding: 40px 24px 80px;
}

/* ===== Notice Bar ===== */
.notice-bar {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 20px;
  background: linear-gradient(135deg, #FFFBEB, #FEF3C7);
  border: 1px solid #FDE68A;
  border-radius: 14px;
  margin-bottom: 40px;
  box-shadow: 0 2px 8px rgba(245, 158, 11, 0.08);
}

.notice-pulse {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #F59E0B;
  animation: pulse-anim 2s infinite;
  flex-shrink: 0;
}

@keyframes pulse-anim {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.5; transform: scale(0.85); }
}

.notice-icon { width: 18px; height: 18px; color: #D97706; flex-shrink: 0; }
.notice-text-wrap { flex: 1; overflow: hidden; height: 20px; position: relative; }
.notice-text {
  display: block;
  color: #92400E;
  font-size: 14px;
  font-weight: 500;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.notice-slide-enter-active, .notice-slide-leave-active { transition: all 0.4s ease; }
.notice-slide-enter-from { transform: translateY(100%); opacity: 0; }
.notice-slide-leave-to { transform: translateY(-100%); opacity: 0; }

.notice-more-btn {
  flex-shrink: 0;
  padding: 5px 14px;
  background: transparent;
  border: 1px solid #D97706;
  border-radius: 20px;
  color: #D97706;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  font-family: inherit;
}
.notice-more-btn:hover { background: #D97706; color: white; }

.notice-detail-info { padding: 4px 0 8px; }
.notice-meta { display: flex; gap: 20px; color: #94A3B8; font-size: 13px; margin-bottom: 20px; padding-bottom: 12px; border-bottom: 1px solid #F1F5F9; }

.premium-notice-dialog :deep(.el-dialog) {
  border-radius: 24px;
  box-shadow: 0 20px 50px rgba(0,0,0,0.15);
}

.notice-hero {
  border-radius: 16px;
  overflow: hidden;
  height: 240px;
  box-shadow: 0 8px 24px rgba(0,0,0,0.08);
}
.notice-hero-img { width: 100%; height: 100%; transition: transform 0.4s; }
.notice-hero-img:hover { transform: scale(1.05); }

.notice-text-body {
  line-height: 1.8;
  color: #334155;
  font-size: 15px;
}
.notice-text-body :deep(p) { margin: 12px 0; }

.gallery-label { font-size: 14px; font-weight: 700; color: #475569; margin-bottom: 12px; }
.gallery-flex { display: flex; gap: 10px; flex-wrap: wrap; }
.gallery-box { width: 80px; height: 80px; border-radius: 8px; overflow: hidden; border: 1px solid #E2E8F0; }
.gallery-box :deep(img) { width: 100%; height: 100%; }

.btn-notice-close {
  background: #1E3A8A;
  color: white;
  border: none;
  padding: 10px 24px;
  font-weight: 600;
}
.btn-notice-close:hover { background: #1d4ed8; transform: translateY(-1px); }

.mb20 { margin-bottom: 20px; }
.mt20 { margin-top: 20px; }


/* ===== Category Scroll ===== */
.category-section { margin-bottom: 40px; }

.category-scroll {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.category-pill {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 10px 20px;
  border: 1.5px solid #E2E8F0;
  background: white;
  border-radius: 50px;
  font-size: 14px;
  font-weight: 500;
  color: #64748B;
  cursor: pointer;
  transition: all 0.2s ease;
  font-family: inherit;
  white-space: nowrap;
}

.category-pill:hover {
  border-color: #3B82F6;
  color: #1E3A8A;
  background: #EFF6FF;
}

.category-pill-active {
  background: #1E3A8A;
  border-color: #1E3A8A;
  color: white;
  box-shadow: 0 4px 12px rgba(30, 58, 138, 0.3);
}

.cat-emoji { font-size: 16px; }

/* ===== Search ===== */
.search-section { margin-bottom: 48px; }

.search-box {
  display: flex;
  align-items: center;
  background: white;
  border: 1.5px solid #E2E8F0;
  border-radius: 16px;
  padding: 6px 6px 6px 20px;
  box-shadow: 0 4px 16px rgba(30, 58, 138, 0.06);
  transition: border-color 0.2s, box-shadow 0.2s;
  max-width: 680px;
}

.search-box:focus-within {
  border-color: #3B82F6;
  box-shadow: 0 4px 20px rgba(59, 130, 246, 0.15);
}

.search-icon {
  width: 20px;
  height: 20px;
  color: #94A3B8;
  flex-shrink: 0;
  margin-right: 10px;
}

.search-input {
  flex: 1;
  border: none;
  outline: none;
  font-size: 15px;
  color: #1E293B;
  background: transparent;
  font-family: inherit;
}

.search-input::placeholder { color: #CBD5E1; }

.search-clear {
  width: 28px;
  height: 28px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
  background: #F1F5F9;
  border-radius: 50%;
  cursor: pointer;
  color: #94A3B8;
  margin-right: 6px;
  padding: 0;
  flex-shrink: 0;
}

.search-clear svg { width: 12px; height: 12px; }

.search-btn {
  padding: 10px 28px;
  background: #1E3A8A;
  color: white;
  border: none;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  font-family: inherit;
  flex-shrink: 0;
}

.search-btn:hover {
  background: #1d4ed8;
  box-shadow: 0 4px 12px rgba(30, 58, 138, 0.3);
}

/* ===== Section Header ===== */
.section-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  margin-bottom: 28px;
}

.section-title {
  font-family: 'Barlow Condensed', 'PingFang SC', sans-serif;
  font-size: 32px;
  font-weight: 800;
  color: #0F172A;
  margin: 0;
  letter-spacing: -0.5px;
}

.section-desc {
  margin: 4px 0 0;
  font-size: 14px;
  color: #94A3B8;
}

.result-count {
  font-size: 13px;
  color: #94A3B8;
  background: #F1F5F9;
  padding: 6px 14px;
  border-radius: 20px;
  font-weight: 500;
}

/* ===== Venue Grid ===== */
.venue-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 24px;
  margin-bottom: 48px;
}

@media (max-width: 480px) { .venue-grid { grid-template-columns: 1fr; } }

/* ===== Venue Card ===== */
.venue-card {
  background: white;
  border-radius: 20px;
  overflow: hidden;
  cursor: pointer;
  border: 1px solid #E2E8F0;
  transition: transform 0.3s ease, box-shadow 0.3s ease, border-color 0.3s ease;
  display: flex;
  flex-direction: column;
}

.venue-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 24px 48px -8px rgba(30, 58, 138, 0.16);
  border-color: #BFDBFE;
}

/* Card Image */
.card-image {
  position: relative;
  height: 176px;
  overflow: hidden;
  flex-shrink: 0;
}

.cover-img {
  width: 100%;
  height: 100%;
  background-size: cover;
  background-position: center;
  transition: transform 0.5s ease;
}

.venue-card:hover .cover-img { transform: scale(1.06); }

.placeholder-img {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  transition: transform 0.5s ease;
}

.venue-card:hover .placeholder-img { transform: scale(1.04); }

.venue-sport-emoji { font-size: 52px; filter: drop-shadow(0 2px 8px rgba(0,0,0,0.15)); }
.venue-img-name { color: rgba(255,255,255,0.85); font-size: 13px; font-weight: 600; text-shadow: 0 1px 4px rgba(0,0,0,0.2); }

/* Status Chip */
.status-chip {
  position: absolute;
  top: 12px;
  left: 12px;
  z-index: 3;
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 10px;
  border-radius: 20px;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.3px;
  backdrop-filter: blur(8px);
}

.chip-open {
  background: rgba(16, 185, 129, 0.9);
  color: white;
}

.chip-closed {
  background: rgba(100, 116, 139, 0.85);
  color: white;
}

.status-dot {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: white;
  opacity: 0.9;
}

/* Card Body */
.card-body {
  padding: 16px 18px 18px;
  display: flex;
  flex-direction: column;
  flex: 1;
}

.card-title-row {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 8px;
  gap: 8px;
}

.venue-name {
  font-size: 15px;
  font-weight: 700;
  color: #0F172A;
  margin: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  flex: 1;
}

.rating-badge {
  display: flex;
  align-items: center;
  gap: 3px;
  font-size: 13px;
  font-weight: 700;
  color: #D97706;
  flex-shrink: 0;
}

.star-icon { width: 13px; height: 13px; }

.venue-addr {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  color: #94A3B8;
  margin: 0 0 12px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.addr-icon { width: 13px; height: 13px; flex-shrink: 0; }

.tag-list {
  display: flex;
  gap: 5px;
  flex-wrap: wrap;
  margin-bottom: 14px;
  flex: 1;
}

.tag-chip {
  padding: 3px 10px;
  background: #EFF6FF;
  color: #3B82F6;
  border-radius: 20px;
  font-size: 11px;
  font-weight: 600;
}

.card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 14px;
  border-top: 1px solid #F1F5F9;
  margin-top: auto;
}

.price-block { display: flex; align-items: baseline; gap: 1px; }

.price-symbol {
  font-size: 13px;
  font-weight: 700;
  color: #F97316;
}

.price-num {
  font-size: 22px;
  font-weight: 800;
  color: #F97316;
  line-height: 1;
}

.price-unit {
  font-size: 11px;
  color: #CBD5E1;
  margin-left: 2px;
}

.book-btn {
  padding: 7px 16px;
  background: #1E3A8A;
  color: white;
  border: none;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s;
  font-family: inherit;
}

.book-btn:hover {
  background: #1d4ed8;
  box-shadow: 0 4px 10px rgba(30, 58, 138, 0.3);
}

/* ===== Pagination ===== */
.pagination-wrap {
  display: flex;
  justify-content: center;
  padding-top: 8px;
}

/* ===== Empty State ===== */
.empty-state {
  text-align: center;
  padding: 80px 24px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
}

.empty-icon { width: 96px; height: 96px; }
.empty-title { font-size: 20px; font-weight: 700; color: #1E293B; margin: 0; }
.empty-desc { font-size: 14px; color: #94A3B8; margin: 0; }

.empty-reset {
  padding: 10px 28px;
  background: #1E3A8A;
  color: white;
  border: none;
  border-radius: 50px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  font-family: inherit;
  margin-top: 8px;
  transition: all 0.2s;
}

.empty-reset:hover {
  background: #1d4ed8;
  box-shadow: 0 4px 14px rgba(30, 58, 138, 0.3);
}
</style>

<style>
/* Unscoped styles for notice content to ensure visibility */
.notice-content img {
  max-width: 100% !important;
  height: auto !important;
  display: block;
  margin: 8px auto;
}
.notice-content p {
  margin: 0.5em 0;
}
</style>
