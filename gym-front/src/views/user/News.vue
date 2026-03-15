<template>
  <div class="news-page pb40">
    <!-- Premium Header Hero -->
    <div class="news-hero">
      <div class="container hero-content">
        <h1 class="hero-title">最新 <span class="text-gradient">资讯</span></h1>
        <p class="hero-desc">探索我们的最新动态、活动通知与官方公告。</p>
        
        <!-- Premium Search Bar -->
        <div class="search-section mt40">
          <div class="search-input-wrapper">
            <el-icon class="search-icon-fixed"><Search /></el-icon>
            <input
              v-model="queryParams.noticeTitle"
              placeholder="搜索标题..."
              class="glass-input"
              @keyup.enter="handleQuery"
            />
            <el-button color="#F97316" class="search-btn" @click="handleQuery">
              搜索
            </el-button>
          </div>
        </div>
      </div>
      
      <!-- Abstract Background Elements -->
      <div class="hero-bg-accent-1"></div>
      <div class="hero-bg-accent-2"></div>
    </div>

    <!-- Main Content: Optimized Grid -->
    <div class="container main-content mt-40">
      <el-skeleton :rows="5" animated :loading="loading">
        <template #default>
          <div v-if="noticeList.length > 0" class="news-standard-grid">
            <div 
              v-for="(item, index) in noticeList" 
              :key="item.noticeId"
              class="standard-card fade-in"
              :style="{ animationDelay: `${index * 50}ms` }"
              @click="openDetail(item)"
            >
              <div class="card-header">
                <div class="type-badge" :class="'type-' + item.noticeType">
                  {{ item.noticeType === '1' ? '通知' : '公告' }}
                </div>
                <div class="card-date">{{ parseTime(item.createTime, '{m}/{d}') }}</div>
              </div>
              
              <div class="card-body">
                <h3 class="card-title">{{ item.noticeTitle }}</h3>
                <div class="card-preview" v-html="stripHtml(item.noticeContent)"></div>
              </div>
              
              <div class="card-footer">
                <div class="card-author">
                  <div class="avatar-mini">{{ item.createBy?.charAt(0).toUpperCase() || '管' }}</div>
                  <span>{{ item.createBy || '管理员' }}</span>
                </div>
                <div class="read-more">
                  查看详情
                  <el-icon><Right /></el-icon>
                </div>
              </div>
            </div>
          </div>
          
          <div v-else class="empty-state">
            <el-empty description="暂无资讯" />
          </div>
        </template>
      </el-skeleton>

      <!-- Pagination -->
      <div class="pagination-wrapper" v-show="total > 0">
        <el-pagination
          v-model:current-page="queryParams.pageNum"
          v-model:page-size="queryParams.pageSize"
          :total="total"
          :page-sizes="[10, 20, 30, 50]"
          layout="total, sizes, prev, pager, next, jumper"
          class="custom-pagination"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </div>

    <!-- Enhanced Detail Dialog -->
    <el-dialog 
      v-model="detailVisible" 
      :title="currentNotice?.noticeTitle" 
      width="800px" 
      class="premium-dialog"
      append-to-body 
      destroy-on-close
      @closed="handleDetailClosed"
    >
      <div 
        v-if="currentNotice" 
        :key="currentNotice.noticeId"
        class="notice-detail-content"
      >
        <div class="detail-meta-bar">
          <span class="meta-tag" :class="'type-' + currentNotice.noticeType">
            {{ currentNotice.noticeType === '1' ? '通知' : '公告' }}
          </span>
          <span class="meta-divider"></span>
          <span class="meta-text"><el-icon><Calendar /></el-icon> {{ parseTime(currentNotice.createTime) }}</span>
          <span class="meta-text"><el-icon><User /></el-icon> {{ currentNotice.createBy || '管理员' }}</span>
        </div>
        
        <div class="detail-rich-content mt20">
          <div v-if="detailLoading" class="detail-loading-wrapper">
             <el-skeleton animated>
               <template #template>
                 <el-skeleton-item variant="p" style="width: 100%; height: 300px; border-radius: 12px;" />
               </template>
             </el-skeleton>
          </div>
          <div v-else class="detail-body-v3">
            <!-- Hero Image Section -->
            <div v-if="extractedImages.length > 0" class="detail-hero-section mb24">
              <el-image 
                :src="extractedImages[0]" 
                fit="cover" 
                class="hero-image"
                :preview-src-list="extractedImages"
                preview-teleported
              />
            </div>

            <!-- Content Section -->
            <div 
              class="detail-text-content" 
              v-html="cleanedContent"
            ></div>

            <!-- Gallery Section -->
            <div v-if="extractedImages.length > 1" class="detail-gallery-section mt32">
              <h4 class="gallery-title">关联图片</h4>
              <div class="gallery-grid">
                <div 
                  v-for="(img, idx) in extractedImages.slice(1)" 
                  :key="idx"
                  class="gallery-item"
                >
                  <el-image 
                    :src="img" 
                    fit="cover" 
                    class="gallery-img"
                    :preview-src-list="extractedImages"
                    :initial-index="idx + 1"
                    preview-teleported
                  />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button plain class="btn-close" @click="detailVisible = false">关闭</el-button>
          <el-button type="primary" color="#7C3AED" class="btn-confirm" @click="detailVisible = false">确认</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="News">
import { ref, onMounted, nextTick } from 'vue'
import request from '@/utils/request'
import { parseTime } from "@/utils/ruoyi"
import { getAnnouncement } from "@/api/gym/announcement"

const loading = ref(true)
const detailLoading = ref(false)
const renderContent = ref(false)
const noticeList = ref([])
const total = ref(0)
const queryParams = ref({
  pageNum: 1,
  pageSize: 10,
  noticeTitle: undefined,
  noticeType: undefined,
  // 必须加上时间倒序条件
  orderByColumn: 'createTime',
  isAsc: 'desc'
})

const detailVisible = ref(false)
const currentNotice = ref(null)
const extractedImages = ref([])
const cleanedContent = ref('')

// 接口调用（不引入API文件，直接写保证不会遗漏或路径错误，基于原先公开的 gym/announcement/list ）
const fetchNotices = (query) => {
  return request({
    url: '/gym/announcement/list',
    method: 'get',
    params: query
  })
}

const getList = () => {
  loading.value = true
  fetchNotices(queryParams.value).then(res => {
    noticeList.value = res.rows
    total.value = res.total
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

const handleQuery = () => {
  queryParams.value.pageNum = 1
  getList()
}

const handleSizeChange = (val) => {
  queryParams.value.pageSize = val
  handleQuery()
}

const handleCurrentChange = (val) => {
  queryParams.value.pageNum = val
  getList()
}

// Strip HTML for list preview
const stripHtml = (html) => {
  if (!html) return ''
  let tmp = document.createElement("DIV")
  tmp.innerHTML = html
  return tmp.textContent || tmp.innerText || ""
}

const openDetail = (item) => {
  if (detailLoading.value) return
  
  detailVisible.value = true
  detailLoading.value = true
  currentNotice.value = { ...item, noticeContent: item.noticeContent || '' }

  // 从详情接口获取最新、完整的公告内容
  getAnnouncement(item.noticeId).then(res => {
    let content = res.data.noticeContent || ''
    
    // 路径转换逻辑：兼容旧的本地存储路径与新的 MinIO 代理路径
    content = content.replace(/src\s*=\s*(['"])([^'"]+)\1/g, (match, quote, src) => {
      let newSrc = src
      const baseUrl = import.meta.env.VITE_APP_BASE_API || ''
      
      // 1. 如果已经是完整地址 (http/https)，检查是否是 MinIO 服务器的地址
      if (src.startsWith('http') || src.startsWith('//')) {
        if (src.includes(':9000/gym-sys/')) {
          const fileName = src.substring(src.lastIndexOf('/') + 1)
          newSrc = baseUrl + '/common/display/minio?name=' + fileName
          return `src=${quote}${newSrc}${quote}`
        }
        return match
      }
      
      // 2. 如果是 base64，不做转换
      if (src.startsWith('data:')) {
        return match
      }
      
      // 3. 处理以 / 开头的绝对路径
      if (newSrc.startsWith('/dev-api/profile')) {
        newSrc = newSrc.replace('/dev-api/profile', '/profile')
      }
      
      if (newSrc.startsWith('/profile') || newSrc.startsWith('/common/display/minio')) {
        if (!newSrc.startsWith(baseUrl)) {
          newSrc = baseUrl + newSrc
        }
        return `src=${quote}${newSrc}${quote}`
      }
      
      return match
    })
    
    // 路径转换完成后，开始提取图片并清理内容
    const images = []
    let processedContent = content
    
    // 使用正则提取所有 img 标签的 src
    const imgRegex = /<img [^>]*src=["']([^"']+)["'][^>]*>/gi
    let match
    while ((match = imgRegex.exec(content)) !== null) {
      images.push(match[1])
    }
    
    // 移除内容中的所有 img 标签
    processedContent = content.replace(/<img [^>]*>/gi, '')
    
    extractedImages.value = images
    cleanedContent.value = processedContent
    currentNotice.value.noticeContent = content
    detailLoading.value = false
  }).catch(() => {
    detailLoading.value = false
    // 如果获取失败，至少保留列表里的预览内容
    if (!currentNotice.value?.noticeContent) {
       currentNotice.value = currentNotice.value || {}
       currentNotice.value.noticeContent = item.noticeContent || ''
       cleanedContent.value = item.noticeContent || ''
    }
  })
}

const handleDetailClosed = () => {
  currentNotice.value = null
  extractedImages.value = []
  cleanedContent.value = ''
  detailLoading.value = false
}

onMounted(() => {
  getList()
})
</script>

<style scoped>
/* @import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;700&display=swap'); */

:root {
  --color-primary: #7C3AED;
  --color-secondary: #A78BFA;
  --color-cta: #F97316;
  --color-background: #FAF5FF;
  --color-text: #4C1D95;
  --shadow-sm: 0 1px 2px rgba(124, 58, 237, 0.05);
  --shadow-md: 0 4px 6px rgba(124, 58, 237, 0.1);
  --shadow-lg: 0 10px 15px rgba(124, 58, 237, 0.1);
  --shadow-xl: 0 20px 25px rgba(124, 58, 237, 0.15);
}

.news-page {
  min-height: 100vh;
  background-color: #FAF5FF;
  font-family: 'DM Sans', 'General Sans', sans-serif;
  color: #4C1D95;
  padding-bottom: 80px;
}

/* Hero Section */
.news-hero {
  position: relative;
  background: #110c1c;
  padding: 80px 0 120px 0;
  text-align: center;
  overflow: hidden;
}

.hero-content {
  position: relative;
  z-index: 10;
}

.hero-tag {
  display: inline-block;
  padding: 6px 14px;
  background: rgba(124, 58, 237, 0.2);
  border: 1px solid rgba(124, 58, 237, 0.3);
  color: #A78BFA;
  border-radius: 100px;
  font-size: 14px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 1px;
  margin-bottom: 24px;
}

.hero-title {
  font-size: 64px;
  font-weight: 800;
  color: white;
  margin: 0 0 20px 0;
  line-height: 0.95;
}

.text-gradient {
  background: linear-gradient(to right, #7C3AED, #F97316);
  -webkit-background-clip: text;
  background-clip: text;
  -webkit-text-fill-color: transparent;
}

.hero-desc {
  font-size: 18px;
  color: #94a3b8;
  max-width: 600px;
  line-height: 1.6;
  margin: 0 auto;
}

/* Search Bar */
.search-section {
  max-width: 500px;
  margin: 40px auto 0;
}

.search-input-wrapper {
  position: relative;
  display: flex;
  align-items: center;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 8px 8px 8px 48px;
  transition: all 0.3s ease;
}

.search-input-wrapper:focus-within {
  border-color: #7C3AED;
  box-shadow: 0 0 0 4px rgba(124, 58, 237, 0.2);
}

.search-icon-fixed {
  position: absolute;
  left: 20px;
  color: #64748b;
  font-size: 20px;
}

.glass-input {
  background: transparent;
  border: none;
  color: white;
  width: 100%;
  font-size: 16px;
  outline: none;
  padding: 10px 0;
}

.glass-input::placeholder {
  color: #64748b;
}

.search-btn {
  border-radius: 12px;
  height: 44px;
  font-weight: 700;
  padding: 0 24px;
  box-shadow: 0 4px 12px rgba(249, 115, 22, 0.3);
}

/* Background Accents */
.hero-bg-accent-1 {
  position: absolute;
  top: -10%;
  right: -5%;
  width: 500px;
  height: 500px;
  background: radial-gradient(circle, rgba(124, 58, 237, 0.15) 0%, transparent 70%);
  filter: blur(60px);
}

.hero-bg-accent-2 {
  position: absolute;
  bottom: -20%;
  left: -2%;
  width: 400px;
  height: 400px;
  background: radial-gradient(circle, rgba(249, 115, 22, 0.1) 0%, transparent 70%);
  filter: blur(80px);
}

/* Main Grid Layout */
.main-content {
  position: relative;
  z-index: 20;
}

.mt-40 { margin-top: -60px; }

.news-standard-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 24px;
}

.standard-card {
  position: relative;
  background: white;
  border-radius: 20px;
  padding: 24px;
  border: 1px solid rgba(124, 58, 237, 0.08);
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  min-height: 240px;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  cursor: pointer;
  box-shadow: 0 4px 20px rgba(76, 29, 149, 0.03);
}

.standard-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 40px rgba(76, 29, 149, 0.08);
  border-color: rgba(124, 58, 237, 0.2);
}

/* Card Internal Elements */
.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.type-badge {
  padding: 4px 10px;
  border-radius: 8px;
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
}

.type-1 { background: #DCFCE7; color: #166534; border: 1px solid #BBF7D0; }
.type-2 { background: #DBEAFE; color: #1E40AF; border: 1px solid #BFDBFE; }

.card-date {
  font-size: 13px;
  font-weight: 600;
  color: #94a3b8;
}

.card-body {
  flex: 1;
}

.card-title {
  font-size: 18px;
  font-weight: 700;
  margin: 0 0 10px 0;
  color: #1e1b4b;
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.card-preview {
  font-size: 14px;
  color: #64748b;
  line-height: 1.6;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 24px;
  padding-top: 16px;
  border-top: 1px solid #f8fafc;
}

.card-author {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  font-weight: 600;
  color: #64748b;
}

.avatar-mini {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: #7C3AED;
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 10px;
}

.read-more {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 13px;
  font-weight: 700;
  color: #7C3AED;
}

/* Animations */
.fade-in {
  opacity: 0;
  transform: translateY(20px);
  animation: fadeIn 0.6s cubic-bezier(0.22, 1, 0.36, 1) forwards;
}

@keyframes fadeIn {
  to { opacity: 1; transform: translateY(0); }
}

/* Pagination */
.pagination-wrapper {
  margin-top: 60px;
  display: flex;
  justify-content: center;
}

.custom-pagination :deep(.el-pager li) {
  background: white !important;
  color: #4C1D95;
  border-radius: 10px;
  border: 1px solid rgba(124, 58, 237, 0.1);
  transition: all 0.2s;
}

.custom-pagination :deep(.el-pager li.is-active) {
  background: #7C3AED !important;
  color: white !important;
  border-color: #7C3AED;
}

/* Premium Dialog */
.premium-dialog :deep(.el-dialog) {
  border-radius: 28px;
  overflow: hidden;
  border: 1px solid rgba(255, 255, 255, 0.1);
  box-shadow: 0 25px 50px -12px rgba(76, 29, 149, 0.25);
}

.premium-dialog :deep(.el-dialog__header) {
  padding: 32px 32px 0;
}

.premium-dialog :deep(.el-dialog__title) {
  font-size: 24px;
  font-weight: 800;
  color: #1e1b4b;
}

.detail-meta-bar {
  display: flex;
  align-items: center;
  gap: 12px;
  padding-bottom: 20px;
  border-bottom: 1px solid #f1f5f9;
}

.meta-tag {
  padding: 4px 12px;
  border-radius: 6px;
  font-size: 12px;
  font-weight: 700;
}

.meta-divider {
  width: 1px;
  height: 14px;
  background: #e2e8f0;
}

.meta-text {
  font-size: 13px;
  color: #64748b;
  display: flex;
  align-items: center;
  gap: 4px;
}

.detail-body-v3 {
  position: relative;
  animation: slideUp 0.4s ease-out;
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

/* Hero Section */
.detail-hero-section {
  width: 100%;
  height: 320px;
  border-radius: 20px;
  overflow: hidden;
  box-shadow: 0 12px 30px rgba(0,0,0,0.1);
  border: 1px solid rgba(255,255,255,0.1);
}

.hero-image {
  width: 100%;
  height: 100%;
  transition: transform 0.5s ease;
}

.hero-image:hover {
  transform: scale(1.02);
}

/* Text Content */
.detail-text-content {
  line-height: 1.8;
  color: #1e293b;
  font-size: 16px;
  padding: 0 4px;
}

.detail-text-content :deep(p) { margin: 16px 0; }
.detail-text-content :deep(strong) { color: #111827; }

/* Gallery Section */
.gallery-title {
  font-size: 18px;
  font-weight: 700;
  color: #1e1b4b;
  margin-bottom: 16px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.gallery-title::before {
  content: '';
  width: 4px;
  height: 18px;
  background: #7C3AED;
  border-radius: 4px;
}

.gallery-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
  gap: 16px;
}

.gallery-item {
  height: 120px;
  border-radius: 12px;
  overflow: hidden;
  border: 1px solid #f1f5f9;
  cursor: pointer;
  transition: all 0.3s ease;
}

.gallery-item:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 16px rgba(124, 58, 237, 0.15);
  border-color: #7C3AED;
}

.gallery-img {
  width: 100%;
  height: 100%;
}

.detail-loading-wrapper {
  min-height: 300px;
  display: flex;
  flex-direction: column;
}

.mb24 { margin-bottom: 24px; }
.mt32 { margin-top: 32px; }

.dialog-footer {
  padding: 0 10px;
  display: flex;
  gap: 12px;
  justify-content: flex-end;
}

.btn-confirm {
  border-radius: 12px;
  font-weight: 700;
  padding-left: 24px;
  padding-right: 24px;
}

.btn-close { border-radius: 12px; font-weight: 600; }

/* Responsive */
@media (max-width: 1024px) {
  .bento-grid { grid-template-columns: repeat(2, 1fr); }
  .card-featured { grid-column: span 2; }
  .hero-title { font-size: 48px; }
}

@media (max-width: 640px) {
  .bento-grid { grid-template-columns: 1fr; }
  .card-featured, .bento-card { grid-column: span 1; grid-row: span 1; }
  .hero-title { font-size: 36px; }
  .hero-desc { font-size: 16px; }
  .news-hero { padding: 80px 0 120px 0; }
}
</style>
