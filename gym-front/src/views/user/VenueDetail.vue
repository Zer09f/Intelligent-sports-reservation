<template>
  <div class="venue-detail-container">
    <!-- Breadcrumb -->
    <div class="breadcrumb-area">
      <el-breadcrumb separator="/">
        <el-breadcrumb-item :to="{ path: '/user/' }">首页</el-breadcrumb-item>
        <el-breadcrumb-item>场馆详情</el-breadcrumb-item>
        <el-breadcrumb-item>{{ venue.name }}</el-breadcrumb-item>
      </el-breadcrumb>
    </div>

    <el-row :gutter="40">
      <!-- Left Column: Gallery & Info -->
      <el-col :span="14">
        <div class="gallery-section">
          <el-carousel v-if="venue.images && venue.images.length > 0" height="400px" trigger="click">
            <el-carousel-item v-for="(img, idx) in venue.images" :key="idx">
              <el-image :src="img" fit="cover" style="width: 100%; height: 100%" />
            </el-carousel-item>
          </el-carousel>
          <div v-else class="placeholder-hero" :style="{ background: venueGradient }">
            <span class="hero-emoji">{{ venueEmoji }}</span>
            <span class="hero-label">{{ venue.name }}</span>
          </div>
        </div>

        <div class="info-section">
          <div class="title-row">
            <h1 class="venue-title">{{ venue.name }}</h1>
            <el-button
              class="favorite-btn"
              :type="isFavorited ? 'warning' : 'default'"
              :icon="isFavorited ? 'StarFilled' : 'Star'"
              round
              @click="toggleFavorite"
            >
              {{ isFavorited ? '已收藏' : '收藏' }}
            </el-button>
          </div>
          <div class="venue-meta">
            <span class="meta-item"><el-icon><location /></el-icon> {{ venue.address }}</span>
            <span class="meta-item"><el-icon><phone /></el-icon> {{ venue.phone }}</span>
          </div>

          <div class="tags-section" v-if="venue.tags && venue.tags.length">
            <el-tag v-for="tag in venue.tags" :key="tag" effect="plain" round class="venue-tag">
              {{ tag }}
            </el-tag>
          </div>

          <div class="description-section">
            <h3>场馆介绍</h3>
            <p>{{ venue.description }}</p>
          </div>

          <div class="facilities-section" v-if="venue.facilities && venue.facilities.length">
            <h3>配套设施</h3>
            <div class="facility-grid">
               <div class="facility-item" v-for="item in venue.facilities" :key="item.name">
                 <el-icon><coffee /></el-icon>
                 <span>{{ item.name }}</span>
               </div>
            </div>
          </div>

          <!-- ===== Reviews Section ===== -->
          <div class="reviews-section">
            <div class="reviews-header">
              <h3>用户评价</h3>
              <div class="reviews-filter" v-if="courts.length > 0">
                <el-select v-model="filterCourtId" placeholder="按场地过滤" clearable size="small"  style="width: 160px;" @change="filterReviews">
                  <el-option v-for="c in courts" :key="c.courtId" :label="c.courtName" :value="c.courtId" />
                </el-select>
              </div>
            </div>

            <div v-if="reviewsLoading" style="text-align: center; padding: 40px 0;">
              <el-icon class="is-loading" :size="28"><loading-icon /></el-icon>
            </div>
            <el-empty v-else-if="filteredReviews.length === 0" description="暂无评价" :image-size="80" />

            <div class="review-list" v-else>
              <div class="review-item" v-for="r in filteredReviews" :key="r.reviewId">
                <div class="reviewer-info">
                  <div class="reviewer-avatar">{{ (r.nickName || r.userName || '匿').charAt(0).toUpperCase() }}</div>
                  <div class="reviewer-detail">
                    <span class="reviewer-name">{{ r.nickName || r.userName || '匿名用户' }}</span>
                    <span class="review-court" v-if="r.courtName">&nbsp;· {{ r.courtName }}</span>
                    <div class="review-meta">
                      <el-rate v-model="r.rating" disabled show-score text-color="#ff9900" size="small" />
                      <span class="review-date">{{ r.createTime ? r.createTime.slice(0,10) : '' }}</span>
                    </div>
                  </div>
                </div>
                <p class="review-content">{{ r.comment }}</p>
                <div class="review-reply-block" v-if="r.reply">
                  <span class="reply-label">🏢 商家回复：</span><span>{{ r.reply }}</span>
                </div>
              </div>
            </div>

            <!-- Pagination for reviews -->
            <div style="display:flex; justify-content:center; margin-top:16px;" v-if="reviewTotal > 5">
              <el-pagination
                small
                layout="prev, pager, next"
                :total="reviewTotal"
                :page-size="5"
                v-model:current-page="reviewPage"
                @current-change="loadVenueReviews"
              />
            </div>
          </div>
        </div>
      </el-col>

      <!-- Right Column: Booking -->
      <el-col :span="10">
        <el-card class="booking-card" shadow="hover">
          <template #header>
            <div class="booking-header">
              <span class="booking-header-title">场地预订</span>
              <span class="price">¥{{ venue.price }}<small>/小时起</small></span>
            </div>
          </template>

          <div class="booking-form">
            <!-- Step 1: Select Court -->
            <div class="form-item">
              <label><span class="step-num">1</span> 选择场地</label>
              <div class="court-list" v-loading="loading">
                <div v-if="courts.length === 0 && !loading" class="no-data">暂无可用场地</div>
                <div
                  v-for="court in courts"
                  :key="court.courtId"
                  class="court-card"
                  :class="{
                    'is-selected': selectedCourt && selectedCourt.courtId === court.courtId,
                    'is-disabled': court.status !== '0'
                  }"
                  @click="selectCourt(court)"
                >
                  <div class="court-info">
                    <span class="court-name">{{ court.courtName }}</span>
                    <span class="court-type" v-if="court.sportTypeName">{{ court.sportTypeName }}</span>
                  </div>
                  <div class="court-price">
                    <span class="currency">¥</span>{{ court.priceDefault || '--' }}
                  </div>
                  <el-icon v-if="selectedCourt && selectedCourt.courtId === court.courtId" class="check-icon"><check /></el-icon>
                </div>
              </div>
            </div>

            <!-- Step 2: Select Date -->
            <div class="form-item">
              <label><span class="step-num">2</span> 选择日期</label>
              <el-date-picker
                v-model="bookingDate"
                type="date"
                placeholder="请选择预约日期"
                :disabled-date="disabledDate"
                style="width: 100%"
                value-format="YYYY-MM-DD"
                @change="onDateChange"
              />
            </div>

            <!-- Step 3: Select Time Slot -->
            <div class="form-item">
              <label><span class="step-num">3</span> 选择时段</label>
              <div class="time-slots">
                <div
                  v-for="slot in timeSlots"
                  :key="slot.label"
                  class="time-slot"
                  :class="{ 'is-selected': selectedSlot && selectedSlot.label === slot.label, 'is-disabled': slot.disabled, 'is-booked': slot.booked }"
                  @click="selectSlot(slot)"
                >
                  {{ slot.label }}
                  <span v-if="slot.booked" class="booked-tag">已约</span>
                </div>
              </div>
            </div>

            <!-- Summary -->
            <div class="booking-summary" v-if="selectedCourt && bookingDate && selectedSlot">
              <div class="summary-row">
                <span>场地</span>
                <span>{{ selectedCourt.courtName }}</span>
              </div>
              <div class="summary-row">
                <span>日期</span>
                <span>{{ bookingDate }}</span>
              </div>
              <div class="summary-row">
                <span>时段</span>
                <span>{{ selectedSlot.label }}</span>
              </div>
              <div class="summary-row total">
                <span>费用</span>
                <span class="amount">¥{{ selectedCourt.priceDefault }}</span>
              </div>
            </div>

            <!-- Submit -->
            <el-button
              type="primary"
              size="large"
              round
              class="submit-btn"
              :disabled="!canSubmit"
              :loading="submitting"
              @click="handleBooking"
            >
              立即预订
            </el-button>
            <p class="tips">预约成功后可在「我的订单」中查看核销码</p>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- Success Dialog -->
    <el-dialog
      v-model="successVisible"
      title="🎉 预约成功"
      width="420px"
      align-center
      :close-on-click-modal="false"
    >
      <div class="success-content">
        <div class="success-icon">✅</div>
        <p class="success-msg">您已成功预约 <strong>{{ selectedCourt?.courtName }}</strong></p>
        <div class="success-detail">
          <span>{{ bookingDate }} {{ selectedSlot?.label }}</span>
        </div>
        <div class="pending-pay-box">
          <span class="pending-label">待支付金额</span>
          <span class="pending-amount">¥{{ selectedCourt?.priceDefault }}</span>
        </div>
        <p class="code-tip">请前往「我的订单」完成支付，支付后获取核销码</p>
        <div class="order-no">订单号：{{ bookingResult.bookingNo }}</div>
      </div>
      <template #footer>
        <el-button type="primary" round @click="goToOrders">去支付</el-button>
        <el-button round @click="handlePayLater">稍后支付</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Location, Phone, Coffee, Check, Loading as LoadingIcon, Star, StarFilled } from '@element-plus/icons-vue'
import { getVenue } from '@/api/gym/venue'
import { createBooking, getBookedSlots } from '@/api/gym/booking'
import { getToken } from '@/utils/auth'
import { isRelogin } from '@/utils/request'
import { listReview } from '@/api/gym/review'
import { getUserProfile } from '@/api/system/user'
import { checkFavorite, addFavorite, cancelFavorite } from '@/api/gym/favorite'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const submitting = ref(false)
const successVisible = ref(false)
const isFavorited = ref(false)

const venue = ref({
  name: '',
  address: '',
  phone: '',
  price: '--',
  description: '',
  tags: [],
  facilities: [],
  openTime: '09:00',
  closeTime: '22:00'
})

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
 
const venueId = ref(null)
const courts = ref([])
const selectedCourt = ref(null)
const bookingDate = ref('')
const selectedSlot = ref(null)
const bookingResult = ref({ bookingNo: '', checkInCode: '' })
const bookedStartTimes = ref([])

// 时段列表（基于营业时间动态生成）
const timeSlots = computed(() => {
  const slots = []
  const startH = parseInt((venue.value.openTime || '09:00').split(':')[0])
  const endH = parseInt((venue.value.closeTime || '22:00').split(':')[0])

  for (let h = startH; h < endH; h++) {
    const s = h.toString().padStart(2, '0') + ':00'
    const e = (h + 1).toString().padStart(2, '0') + ':00'
    slots.push({ label: `${s} - ${e}`, start: s, end: e })
  }
  // 如果选的是今天，则禁用已过去的时段
  const today = new Date().toISOString().slice(0, 10)
  const now = new Date()
  const currentHour = now.getHours()
  const currentMin = now.getMinutes()
  return slots.map(s => {
    let disabled = false
    let booked = false
    if (bookingDate.value === today) {
      const slotHour = parseInt(s.start.split(':')[0])
      if (slotHour <= currentHour) {
        disabled = true
      }
    }
    // 标记已被预约的时段
    if (bookedStartTimes.value.includes(s.start)) {
      disabled = true
      booked = true
    }
    return { ...s, disabled, booked }
  })
})

const canSubmit = computed(() => {
  return selectedCourt.value && bookingDate.value && selectedSlot.value
})

// 渐变配色
const venueGradients = [
  'linear-gradient(135deg, #1e40af 0%, #3b82f6 50%, #93c5fd 100%)',
  'linear-gradient(135deg, #92400e 0%, #f59e0b 50%, #fde68a 100%)',
  'linear-gradient(135deg, #065f46 0%, #10b981 50%, #6ee7b7 100%)',
  'linear-gradient(135deg, #312e81 0%, #6366f1 50%, #a5b4fc 100%)',
]
const venueEmojis = ['🏸', '🏀', '🎾', '⚽', '🏓', '🏊']
const venueGradient = ref(venueGradients[0])
const venueEmoji = ref('🏟️')

// Reviews
const allReviews = ref([])
const filteredReviews = ref([])
const reviewsLoading = ref(false)
const reviewTotal = ref(0)
const reviewPage = ref(1)
const filterCourtId = ref(null)

onMounted(() => {
  loadVenueDetail()
})

async function loadVenueDetail() {
  loading.value = true
  try {
    const id = route.params.id
    venueId.value = id
    const idx = (Number(id) || 0) % venueGradients.length
    venueGradient.value = venueGradients[idx]
    venueEmoji.value = venueEmojis[idx % venueEmojis.length]

    const res = await getVenue(id)
    const v = res.data
    if (v) {
      venue.value = {
        name: v.venueName || '',
        address: v.address || '',
        phone: v.phone || '',
        price: v.minPrice || '--',
        description: v.intro || '暂无介绍',
        tags: v.tags ? v.tags.split(',') : [],
        facilities: parseFacilities(v.facilities),
        images: v.images ? v.images.split(',').filter(item => item && item.trim() !== "").map(img => formatMediaUrl(img)) : [],
        openTime: v.openTime,
        closeTime: v.closeTime
      }
    }
    if (res.courts && res.courts.length > 0) {
      courts.value = res.courts.filter(c => c.status === '0')
    }
  } catch (e) {
    console.error('加载场馆详情失败', e)
  } finally {
    loading.value = false
  }
  
  if (getToken()) {
    checkIsFavorited()
  }
  
  // Load reviews after venue detail fetched
  loadVenueReviews()
}

async function checkIsFavorited() {
  try {
    const res = await checkFavorite(venueId.value)
    isFavorited.value = res.data || false
  } catch (error) {
    console.error('检查收藏状态失败', error)
  }
}

async function toggleFavorite() {
  if (!getToken()) {
    isRelogin.show = true
    ElMessageBox.confirm('您必须先登录才能收藏场馆', '系统提示', { 
      confirmButtonText: '去登录', cancelButtonText: '取消', type: 'warning' 
    }).then(() => {
      isRelogin.show = false
      router.push(`/login?redirect=${route.fullPath}`)
    }).catch(() => {
      isRelogin.show = false
    })
    return
  }
  try {
    if (isFavorited.value) {
      await cancelFavorite(venueId.value)
      ElMessage.success('已取消收藏')
      isFavorited.value = false
    } else {
      await addFavorite({ venueId: venueId.value })
      ElMessage.success('收藏成功')
      isFavorited.value = true
    }
  } catch (e) {
    ElMessage.error(isFavorited.value ? '取消收藏失败' : '收藏失败')
  }
}

function parseFacilities(str) {
  if (!str) return []
  try {
    return JSON.parse(str)
  } catch {
    return str.split(',').map(f => ({ name: f.trim() }))
  }
}

async function loadVenueReviews() {
  if (!venueId.value) return
  reviewsLoading.value = true
  try {
    const query = {
      venueId: venueId.value,
      pageNum: reviewPage.value,
      pageSize: 5
    }
    // 如果选择了具体场地，将 courtId 传给后端
    // 后端通过 bookingId join court过滤，这里利用前端再过滤
    const res = await listReview(query)
    allReviews.value = res.rows || []
    reviewTotal.value = res.total || 0
    // 本地过滤当前页 courtId
    if (filterCourtId.value) {
      filteredReviews.value = allReviews.value.filter(r => Number(r.courtId) === Number(filterCourtId.value))
    } else {
      filteredReviews.value = allReviews.value
    }
  } catch (e) {
    console.error('加载评价失败', e)
  } finally {
    reviewsLoading.value = false
  }
}

function filterReviews() {
  // 切换场地过滤时重置到第一页，并刷新列表
  reviewPage.value = 1
  loadVenueReviews()
}

function selectCourt(court) {
  if (court.status !== '0') return
  selectedCourt.value = court
  selectedSlot.value = null
  fetchBookedSlots()
}

const disabledDate = (time) => {
  return time.getTime() < Date.now() - 8.64e7
}

function onDateChange() {
  selectedSlot.value = null
  fetchBookedSlots()
}

function selectSlot(slot) {
  if (slot.disabled || slot.booked) return
  selectedSlot.value = slot
}

// 查询已被预约的时段
async function fetchBookedSlots() {
  if (!selectedCourt.value || !bookingDate.value) {
    bookedStartTimes.value = []
    return
  }
  try {
    const res = await getBookedSlots(selectedCourt.value.courtId, bookingDate.value)
    bookedStartTimes.value = res.data || []
    // 如果当前选中的时段已被预约，则清除选择
    if (selectedSlot.value && bookedStartTimes.value.includes(selectedSlot.value.start)) {
      selectedSlot.value = null
    }
  } catch (e) {
    console.error('查询已预约时段失败', e)
  }
}

async function handleBooking() {
  if (!getToken()) {
    ElMessage.warning('请先登录后再预约')
    router.push('/login?redirect=' + route.fullPath)
    return
  }

  // 检查用户是否绑定了手机号
  try {
    const profileRes = await getUserProfile()
    const phone = profileRes?.data?.phonenumber
    if (!phone) {
      await ElMessageBox.confirm(
        '您还未绑定手机号。预约场地需要操作人联系方式，请先前往个人中心绑定手机号再进行预约。',
        '需要绑定手机号',
        {
          confirmButtonText: '去绑定',
          cancelButtonText: '取消',
          type: 'warning'
        }
      )
      router.push('/user/center')
      return
    }
  } catch (e) {
    // 用户点击取消或接口异常时不允许继续预约
    return
  }

  if (!canSubmit.value) {
    ElMessage.warning('请完善预约信息：选择场地、日期和时段')
    return
  }

  try {
    await ElMessageBox.confirm(
      `确认预约 ${selectedCourt.value.courtName}？\n日期：${bookingDate.value}\n时段：${selectedSlot.value.label}\n费用：¥${selectedCourt.value.priceDefault}`,
      '确认预约',
      { confirmButtonText: '确认预约', cancelButtonText: '取消', type: 'info' }
    )
  } catch {
    return
  }

  submitting.value = true
  try {
    const res = await createBooking({
      venueId: venueId.value,
      courtId: selectedCourt.value.courtId,
      amount: selectedCourt.value.priceDefault,
      bookingDate: bookingDate.value,
      startTime: selectedSlot.value.start,
      endTime: selectedSlot.value.end
    })
    bookingResult.value = {
      bookingNo: res.bookingNo,
      checkInCode: res.checkInCode
    }
    successVisible.value = true
  } catch (e) {
    ElMessage.error('预约失败：' + (e.msg || e.message || '请稍后重试'))
  } finally {
    submitting.value = false
  }
}

function goToOrders() {
  successVisible.value = false
  router.push('/user/my-bookings')
}

function handlePayLater() {
  successVisible.value = false
  selectedSlot.value = null
  fetchBookedSlots()
}
</script>

<style scoped>
.venue-detail-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 24px 20px;
}

.breadcrumb-area { margin-bottom: 24px; }

/* ===== Hero ===== */
.gallery-section {
  border-radius: 16px;
  overflow: hidden;
  margin-bottom: 24px;
}

.placeholder-hero {
  width: 100%;
  height: 400px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.hero-emoji {
  font-size: 72px;
  filter: drop-shadow(0 4px 12px rgba(0,0,0,0.2));
}

.hero-label {
  font-size: 18px;
  font-weight: 600;
  color: rgba(255,255,255,0.85);
  text-shadow: 0 1px 4px rgba(0,0,0,0.2);
}

/* ===== Info ===== */
.venue-title {
  font-size: 32px;
  font-weight: 800;
  color: #1E293B;
  margin: 0;
}

.title-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 24px;
}

.favorite-btn {
  font-weight: 500;
  font-size: 15px;
  color: #1e293b;
}

.venue-meta {
  display: flex;
  gap: 24px;
  color: #64748b;
  margin-bottom: 20px;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.tags-section { margin-bottom: 32px; }
.venue-tag { margin-right: 8px; }
.description-section, .facilities-section { margin-bottom: 32px; }

h3 {
  font-size: 18px;
  font-weight: 700;
  margin-bottom: 16px;
  color: #1e293b;
}

.description-section p {
  color: #64748b;
  line-height: 1.6;
}

.facility-grid { display: flex; gap: 24px; }

.facility-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  color: #64748b;
  font-size: 14px;
}

.facility-item .el-icon { font-size: 24px; color: #2563EB; }

/* ===== Booking Card ===== */
.booking-card {
  border: none;
  border-radius: 16px;
  position: sticky;
  top: 88px;
}

.booking-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.booking-header-title {
  font-weight: 700;
  font-size: 18px;
  color: #1e293b;
}

.price {
  color: #EF4444;
  font-size: 24px;
  font-weight: 700;
}

.price small {
  font-size: 13px;
  color: #94a3b8;
  font-weight: 400;
}

.form-item { margin-bottom: 20px; }

.form-item label {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 12px;
  font-weight: 600;
  font-size: 15px;
  color: #1e293b;
}

.step-num {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: #2563EB;
  color: #fff;
  font-size: 12px;
  font-weight: 700;
}

/* ===== Court List ===== */
.court-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
  max-height: 200px;
  overflow-y: auto;
}

.no-data {
  text-align: center;
  padding: 20px;
  color: #94a3b8;
  font-size: 14px;
}

.court-card {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 14px;
  border: 2px solid #e2e8f0;
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
}

.court-card:hover { border-color: #93c5fd; background: #F8FAFC; }
.court-card.is-selected { border-color: #2563EB; background: #EFF6FF; }
.court-card.is-disabled { background: #F8FAFC; border-color: #E2E8F0; cursor: not-allowed; opacity: 0.5; }

.court-info {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.court-name { font-weight: 600; font-size: 14px; color: #1e293b; }
.court-type { font-size: 12px; color: #94a3b8; }

.court-price { font-size: 18px; font-weight: 700; color: #EF4444; }
.court-price .currency { font-size: 13px; }

.check-icon {
  position: absolute;
  top: 6px;
  right: 6px;
  color: #2563EB;
  font-size: 16px;
}

/* ===== Time Slots ===== */
.time-slots {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 8px;
}

.time-slot {
  border: 1.5px solid #e2e8f0;
  border-radius: 8px;
  padding: 10px 8px;
  text-align: center;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  color: #475569;
  background: #fff;
  transition: all 0.2s ease;
}

.time-slot:hover:not(.is-disabled) {
  border-color: #93c5fd;
  color: #2563EB;
}

.time-slot.is-selected {
  background: #2563EB;
  color: #fff;
  border-color: #2563EB;
}

.time-slot.is-disabled {
  background: #F1F5F9;
  color: #CBD5E1;
  border-color: #E2E8F0;
  cursor: not-allowed;
  text-decoration: line-through;
}

.time-slot.is-booked {
  background: #FEF2F2;
  color: #FCA5A5;
  border-color: #FECACA;
  cursor: not-allowed;
  text-decoration: none;
  position: relative;
}

.booked-tag {
  display: inline-block;
  font-size: 11px;
  background: #EF4444;
  color: #fff;
  padding: 1px 6px;
  border-radius: 4px;
  margin-left: 6px;
  font-weight: 600;
}

/* ===== Summary ===== */
.booking-summary {
  background: #F8FAFC;
  border-radius: 10px;
  padding: 14px 16px;
  margin-bottom: 16px;
}

.summary-row {
  display: flex;
  justify-content: space-between;
  padding: 4px 0;
  font-size: 13px;
  color: #64748b;
}

.summary-row.total {
  border-top: 1px dashed #e2e8f0;
  margin-top: 8px;
  padding-top: 10px;
  font-weight: 700;
  font-size: 15px;
  color: #1e293b;
}

.summary-row .amount { color: #EF4444; font-size: 18px; }

/* ===== Submit ===== */
.submit-btn {
  width: 100%;
  font-weight: 700;
  font-size: 16px;
  height: 48px;
}

.tips {
  font-size: 12px;
  color: #94a3b8;
  text-align: center;
  margin-top: 12px;
}

/* ===== Success Dialog ===== */
.success-content { text-align: center; padding: 8px 0; }
.success-icon { font-size: 48px; margin-bottom: 12px; }

.success-msg {
  font-size: 16px;
  color: #1e293b;
  margin-bottom: 8px;
}

.success-detail {
  font-size: 14px;
  color: #64748b;
  margin-bottom: 20px;
}

.code-display {
  background: linear-gradient(135deg, #EFF6FF, #DBEAFE);
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 12px;
}

.code-label {
  display: block;
  font-size: 13px;
  color: #64748b;
  margin-bottom: 8px;
}

.code-value {
  font-size: 36px;
  font-weight: 800;
  letter-spacing: 8px;
  color: #2563EB;
}

.code-tip {
  font-size: 13px;
  color: #94a3b8;
  margin-bottom: 8px;
}

.order-no {
  font-size: 12px;
  color: #cbd5e1;
}

.pending-pay-box {
  background: linear-gradient(135deg, #FFF7ED, #FFEDD5);
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 12px;
  text-align: center;
}

.pending-label {
  display: block;
  font-size: 13px;
  color: #9a3412;
  margin-bottom: 8px;
}

.pending-amount {
  font-size: 36px;
  font-weight: 800;
  color: #EF4444;
}

/* ===== User Reviews ===== */
.reviews-section {
  margin-top: 40px;
  padding-top: 32px;
  border-top: 1px solid #e2e8f0;
}

.reviews-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.reviews-header h3 {
  margin-bottom: 0;
}

.review-list {
  display: flex;
  flex-direction: column;
  gap: 0;
}

.review-item {
  padding: 16px 0;
  border-bottom: 1px solid #f1f5f9;
}

.review-item:last-child {
  border-bottom: none;
}

.reviewer-info {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 10px;
}

.reviewer-avatar {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: linear-gradient(135deg, #6366f1, #a5b4fc);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  font-weight: 700;
  flex-shrink: 0;
}

.reviewer-detail {
  flex: 1;
}

.reviewer-name {
  font-size: 14px;
  font-weight: 600;
  color: #1e293b;
}

.review-court {
  font-size: 12px;
  color: #64748b;
}

.review-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-top: 4px;
}

.review-date {
  font-size: 12px;
  color: #94a3b8;
}

.review-content {
  font-size: 14px;
  color: #475569;
  line-height: 1.6;
  margin: 0 0 10px 52px;
  padding: 10px 14px;
  background: #f8fafc;
  border-radius: 8px;
}

.review-reply-block {
  margin-left: 52px;
  border-left: 3px solid #409EFF;
  padding: 8px 12px;
  background: #f0f7ff;
  border-radius: 0 8px 8px 0;
  font-size: 13px;
  color: #1e293b;
  line-height: 1.6;
}

.reply-label {
  font-weight: 600;
  color: #2563EB;
  margin-right: 4px;
}

</style>
