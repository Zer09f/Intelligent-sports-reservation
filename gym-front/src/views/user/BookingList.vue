<template>
  <div class="booking-list-container">
    <h2 class="page-title">我的预订</h2>

    <!-- Tab Filter -->
    <el-tabs v-model="activeTab" @tab-change="handleTabChange">
      <el-tab-pane label="全部" name="all" />
      <el-tab-pane label="待支付" name="0" />
      <el-tab-pane label="已支付" name="1" />
      <el-tab-pane label="已核销" name="2" />
      <el-tab-pane label="已取消" name="3" />
      <el-tab-pane label="已过期" name="6" />
      <el-tab-pane label="我的评价" name="reviews" />
    </el-tabs>

    <!-- Loading -->
    <div v-if="loading" style="text-align: center; padding: 60px 0;">
      <el-icon class="is-loading" :size="32"><loading /></el-icon>
    </div>

    <!-- Empty (Bookings) -->
    <el-empty v-else-if="activeTab !== 'reviews' && bookings.length === 0" description="暂无订单" />

    <!-- My Reviews Tab -->
    <template v-else-if="activeTab === 'reviews'">
      <el-empty v-if="myReviews.length === 0" description="暂无评价，去核销过的订单进行评价吧" />
      <div v-else>
        <el-card v-for="review in myReviews" :key="review.reviewId" class="booking-card review-card" shadow="hover">
          <template #header>
            <div class="card-header">
              <div class="header-left">
                <span class="booking-no">🏠 {{ review.venueName }}</span>
                <span class="court-name-tag">{{ review.courtName }}</span>
              </div>
              <span class="booking-time">{{ review.createTime }}</span>
            </div>
          </template>
          <div class="review-display">
            <div class="review-score-row">
              <el-rate v-model="review.rating" disabled show-score text-color="#ff9900" />
            </div>
            <div class="review-comment">
              <el-icon><chatround /></el-icon>
              <span>{{ review.comment }}</span>
            </div>
            <div class="review-reply" v-if="review.reply">
              <div class="reply-label">🏢 商家回复：</div>
              <div class="reply-content">{{ review.reply }}</div>
              <div class="reply-time">🗓️ {{ formatDate(review.replyTime) }}</div>
            </div>
            <div class="no-reply" v-else>
              <el-icon><clock /></el-icon> 商家暂未回复
            </div>
          </div>
        </el-card>

        <!-- Reviews Pagination -->
        <div v-if="reviewTotal > 0" class="pagination-container">
          <el-pagination
            v-model:current-page="reviewPageNum"
            v-model:page-size="reviewPageSize"
            :page-sizes="[10, 20, 50]"
            background
            layout="total, sizes, prev, pager, next, jumper"
            :total="reviewTotal"
            @size-change="val => { reviewPageSize.value = val; loadMyReviews() }"
            @current-change="val => { reviewPageNum.value = val; loadMyReviews() }"
          />
        </div>
      </div>
    </template>

    <!-- Booking Cards -->
    <el-card v-for="item in bookings" v-show="activeTab !== 'reviews'" :key="item.bookingId" class="booking-card" shadow="hover">
      <template #header>
        <div class="card-header">
          <div class="header-left">
            <span class="booking-no">订单号: {{ item.bookingNo }}</span>
            <el-tag :type="statusTag(item.status)" size="small" effect="dark">
              {{ statusLabel(item.status) }}
            </el-tag>
          </div>
          <span class="booking-time">{{ item.createTime }}</span>
        </div>
      </template>
      <div class="card-body" @click="openDetailDialog(item)" style="cursor: pointer;">
        <div class="info-grid">
          <p><strong>场馆：</strong>{{ item.venueName || '—' }}</p>
          <p><strong>场地：</strong>{{ item.courtName || '—' }}</p>
          <p><strong>预约日期：</strong>{{ item.bookingDate || '—' }}</p>
          <p><strong>预约时段：</strong>{{ (item.startTime && item.endTime) ? (item.startTime + ' - ' + item.endTime) : '—' }}</p>
          <p><strong>手机号：</strong>{{ item.userPhone || '—' }}</p>
          <p><strong>金额：</strong><span class="amount">¥{{ item.amount }}</span></p>
        </div>
        <!-- 支付倒计时 -->
        <div v-if="item.status === 0 && getCountdown(item) !== null" class="countdown-bar">
          <span class="countdown-label">⏰ 请在</span>
          <span class="countdown-time" :class="{ 'is-urgent': isUrgent(item) }">{{ getCountdown(item) }}</span>
          <span class="countdown-label">内完成支付，超时将自动取消</span>
        </div>
        <div class="card-actions" @click.stop>
          <el-button v-if="item.status === 0" type="danger" size="small" round @click="openPayDialog(item)">去支付</el-button>
          <el-button v-if="item.status === 1 && item.checkInCode" type="primary" size="small" round @click="showCode(item)">查看核销码</el-button>
          <!-- 已评价时显示标签，未评价时才显示按鈕 -->
          <el-tag v-if="item.status === 2 && reviewedBookingIds.has(item.bookingId)" type="success" size="small" effect="plain">✅ 已评价</el-tag>
          <el-button v-else-if="item.status === 2 && !reviewedBookingIds.has(item.bookingId)" type="success" size="small" round @click="openReviewDialog(item)">评价反馈</el-button>
          <el-button v-if="item.status === 0 || item.status === 1" size="small" round @click="handleCancel(item)">取消订单</el-button>
        </div>
      </div>
    </el-card>

    <!-- Pagination -->
    <div v-if="activeTab !== 'reviews' && total > 0" class="pagination-container">
      <el-pagination
        v-model:current-page="pageNum"
        v-model:page-size="pageSize"
        :page-sizes="[10, 20, 50, 100]"
        background
        layout="total, sizes, prev, pager, next, jumper"
        :total="total"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </div>

    <!-- ===== Payment Dialog ===== -->
    <el-dialog
      v-model="payDialogVisible"
      :title="payStep === 1 ? '订单支付' : '扫码支付'"
      width="460px"
      align-center
      :close-on-click-modal="false"
      @closed="onPayDialogClosed"
    >
      <!-- Step 1: Select Payment Method -->
      <div v-if="payStep === 1 && payingOrder" class="pay-step1">
        <div class="pay-order-info">
          <div class="pay-info-row"><span>场馆</span><span>{{ payingOrder.venueName }}</span></div>
          <div class="pay-info-row"><span>场地</span><span>{{ payingOrder.courtName }}</span></div>
          <div class="pay-info-row" v-if="payingOrder.bookingDate"><span>日期</span><span>{{ payingOrder.bookingDate }}</span></div>
          <div class="pay-info-row" v-if="payingOrder.startTime"><span>时段</span><span>{{ payingOrder.startTime }} - {{ payingOrder.endTime }}</span></div>
          <div class="pay-info-row pay-amount-row"><span>应付金额</span><span class="pay-amount">¥{{ payingOrder.amount }}</span></div>
        </div>

        <div class="pay-method-section">
          <h4>选择支付方式</h4>
          <div class="pay-method-list">
            <!-- 微信支付 -->
            <div class="pay-method-item" :class="{ 'is-active': selectedPayType === 0 }" @click="selectedPayType = 0">
              <span class="radio-circle" :class="{ checked: selectedPayType === 0 }"></span>
              <svg class="pay-icon wechat-icon" viewBox="0 0 1024 1024" width="28" height="28">
                <path d="M664.3 327.8c-9.2 0-18.2 0.7-27.1 1.8C610.8 240 517.8 178 410.5 178c-124.5 0-225.5 89.2-225.5 199.3 0 63.3 33.8 120.3 86.8 157.4l-21.7 65.2 75.9-37.9c26.5 7.6 54.6 12.5 83.9 13.1-2.6-11.8-4.2-24-4.2-36.6C405.7 424.2 505.2 327.8 664.3 327.8zM505.2 286c15.5 0 28 12.6 28 28s-12.6 28-28 28-28-12.6-28-28S489.7 286 505.2 286zM326 342c-15.5 0-28-12.6-28-28s12.6-28 28-28 28 12.6 28 28S341.5 342 326 342z" fill="#07C160"/>
                <path d="M838.8 538.5c0-92.4-89.2-167.4-188.5-167.4-105.8 0-188.5 75-188.5 167.4 0 92.5 82.7 167.4 188.5 167.4 22.2 0 43.3-3.8 63-10.3l60.5 30.3-17.3-51.8C800.9 641.3 838.8 593.4 838.8 538.5zM601.6 510.5c-12.4 0-22.4-10-22.4-22.4s10-22.4 22.4-22.4 22.4 10 22.4 22.4S614 510.5 601.6 510.5zM699.2 510.5c-12.4 0-22.4-10-22.4-22.4s10-22.4 22.4-22.4 22.4 10 22.4 22.4S711.6 510.5 699.2 510.5z" fill="#07C160"/>
              </svg>
              <span class="pay-method-text">微信支付</span>
            </div>
            <!-- 支付宝 -->
            <div class="pay-method-item" :class="{ 'is-active': selectedPayType === 1 }" @click="selectedPayType = 1">
              <span class="radio-circle" :class="{ checked: selectedPayType === 1 }"></span>
              <svg class="pay-icon alipay-icon" viewBox="0 0 1024 1024" width="28" height="28">
                <path d="M197.9 638.3c-23.4-50.2-36.4-106.3-36.4-165.3 0-212.6 172.4-385 385-385s385 172.4 385 385c0 59-13 115.1-36.4 165.3C815.6 576.9 663.1 504 576.8 467.4c38.1-69.2 62.5-143.9 62.5-143.9H438.8v51.7h145.8v25.1H418.3v62.1h166.3s-25.6 71.2-66.3 138.2c-57.9-22.5-134.1-43.1-196.1-32.5-83.3 14.2-135.4 74.2-124.3 144.9 11.1 70.7 81.5 114.7 168.3 97.2 55.7-11.2 105.3-49.2 142.9-98.3 64.3 32.1 193.1 92.3 282.9 131.4-55.7 39.4-123.4 66.4-196.6 77.5-16.2 2.5-32.8 3.7-49.7 3.7-212.6 0-385-172.4-385-385z" fill="#1677FF"/>
                <path d="M377 704.3c-62.1 17.5-107.5-4.2-115.6-46.8-8.1-42.5 20.9-91.2 89.2-102.3 43.7-7.1 100.1 3.8 152.6 22.2-32.3 56.3-73.7 113.3-126.2 126.9z" fill="#1677FF"/>
              </svg>
              <span class="pay-method-text">支付宝</span>
            </div>
          </div>
        </div>
      </div>

      <!-- Step 2: QR Code Scan -->
      <div v-if="payStep === 2 && payingOrder" class="pay-step2">
        <div class="qr-brand-bar" :class="selectedPayType === 0 ? 'wechat-brand' : 'alipay-brand'">
          <span class="qr-brand-icon">{{ selectedPayType === 0 ? '💬' : '🔷' }}</span>
          <span>{{ selectedPayType === 0 ? '微信支付' : '支付宝' }}</span>
        </div>

        <div class="qr-area" :class="selectedPayType === 0 ? 'wechat-qr' : 'alipay-qr'">
          <canvas ref="qrCanvas" width="200" height="200" class="qr-canvas"></canvas>
          <div class="qr-amount">¥{{ payingOrder.amount }}</div>
        </div>

        <p class="qr-tip">
          请使用 <strong>{{ selectedPayType === 0 ? '微信' : '支付宝' }}</strong> 扫描二维码完成支付
        </p>

        <!-- Scanning simulation -->
        <div v-if="!scanning" class="scan-action">
          <el-button type="primary" round size="large" class="scan-btn" @click="simulateScan">
            模拟扫码支付
          </el-button>
        </div>
        <div v-else class="scanning-status">
          <div class="scan-progress">
            <el-icon class="is-loading"><loading /></el-icon>
            <span>{{ scanStatusText }}</span>
          </div>
          <el-progress :percentage="scanProgress" :show-text="false" :stroke-width="4"
            :color="selectedPayType === 0 ? '#07C160' : '#1677FF'" />
        </div>
      </div>

      <template #footer>
        <template v-if="payStep === 1">
          <el-button round @click="payDialogVisible = false">取消</el-button>
          <el-button type="primary" round @click="goToStep2">确认支付 ¥{{ payingOrder?.amount }}</el-button>
        </template>
        <template v-if="payStep === 2 && !scanning">
          <el-button round @click="payStep = 1">返回</el-button>
        </template>
      </template>
    </el-dialog>

    <!-- ===== Payment Success Dialog ===== -->
    <el-dialog
      v-model="paySuccessVisible"
      title="🎉 支付成功"
      width="400px"
      align-center
      :close-on-click-modal="false"
    >
      <div class="pay-success-content">
        <div class="pay-success-anim">
          <div class="checkmark-circle" :class="selectedPayType === 0 ? 'wechat-success' : 'alipay-success'">
            <svg viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
              <polyline points="20 6 9 17 4 12"></polyline>
            </svg>
          </div>
        </div>
        <p class="pay-success-msg">{{ selectedPayType === 0 ? '微信' : '支付宝' }}支付成功！</p>
        <div class="pay-success-amount">¥{{ payingOrder?.amount }}</div>

        <div class="code-display" v-if="payingOrder?.checkInCode">
          <span class="code-label">核销码</span>
          <span class="code-value">{{ payingOrder.checkInCode }}</span>
        </div>
        <p class="code-tip">请到场后向工作人员出示核销码完成签到</p>
      </div>
      <template #footer>
        <el-button type="primary" round @click="paySuccessVisible = false; loadBookings()">知道了</el-button>
      </template>
    </el-dialog>

    <!-- ===== Review Dialog ===== -->
    <el-dialog
      v-model="reviewDialogVisible"
      title="订单评价反馈"
      width="500px"
      align-center
    >
      <div v-if="reviewingOrder" class="review-form">
        <div class="review-target">
          对 <strong>{{ reviewingOrder.venueName }} - {{ reviewingOrder.courtName }}</strong> 的环境和服务进行评价：
        </div>
        <el-form :model="reviewForm" label-position="top">
          <el-form-item label="整体评分">
            <el-rate v-model="reviewForm.rating" show-text :texts="['极差', '失望', '一般', '满意', '惊喜']" />
          </el-form-item>
          <el-form-item label="详细评价">
            <el-input 
              v-model="reviewForm.comment" 
              type="textarea" 
              :rows="4" 
              placeholder="请输入您的评价内容，例如场馆环境、设施、场地质量等..."
              maxlength="500"
              show-word-limit
            />
          </el-form-item>
        </el-form>
      </div>
      <template #footer>
        <el-button round @click="reviewDialogVisible = false">取消</el-button>
        <el-button type="primary" round :loading="submitReviewLoading" @click="submitReview">提交评价</el-button>
      </template>
    </el-dialog>

    <!-- ===== Detail Dialog ===== -->
    <el-dialog
      v-model="detailDialogVisible"
      title="订单详情"
      width="500px"
      align-center
    >
      <div v-if="detailOrder" class="detail-dialog-content">
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="订单编号" label-class-name="detail-label">{{ detailOrder.bookingNo }}</el-descriptions-item>
          <el-descriptions-item label="状态" label-class-name="detail-label">
            <el-tag :type="statusTag(detailOrder.status)" size="small" effect="dark">
              {{ statusLabel(detailOrder.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="下单时间" label-class-name="detail-label">{{ detailOrder.createTime }}</el-descriptions-item>
          <el-descriptions-item label="手机号" label-class-name="detail-label">{{ detailOrder.userPhone || '—' }}</el-descriptions-item>
          <el-descriptions-item label="场馆" label-class-name="detail-label">{{ detailOrder.venueName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="场地" label-class-name="detail-label">{{ detailOrder.courtName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="预约日期" label-class-name="detail-label">{{ detailOrder.bookingDate || '—' }}</el-descriptions-item>
          <el-descriptions-item label="预约时段" label-class-name="detail-label">{{ (detailOrder.startTime && detailOrder.endTime) ? (detailOrder.startTime + ' - ' + detailOrder.endTime) : '—' }}</el-descriptions-item>
          <el-descriptions-item label="实付金额" label-class-name="detail-label">
            <span class="amount" style="font-size:16px;">¥{{ detailOrder.amount }}</span>
          </el-descriptions-item>
        </el-descriptions>
        <div v-if="detailOrder.cancelReason" style="margin-top: 16px;">
          <el-alert
            :title="detailOrder.status === 3 ? '取消原因' : '订单说明'"
            :description="detailOrder.cancelReason"
            :type="detailOrder.status === 6 ? 'error' : 'warning'"
            :closable="false"
            show-icon
          />
        </div>
      </div>
      <template #footer>
        <el-button round @click="detailDialogVisible = false">关闭窗口</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, nextTick, onMounted, onUnmounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Loading, Clock, ChatRound } from '@element-plus/icons-vue'
import { myBookings, cancelBooking, payBooking, reviewBooking } from '@/api/gym/booking'
import { listMyReview } from '@/api/gym/review'

const activeTab = ref('all')
const bookings = ref([])
const myReviews = ref([])
const loading = ref(false)

// Pagination state for Bookings
const pageNum = ref(1)
const pageSize = ref(10)
const total = ref(0)
// Pagination state for Reviews
const reviewPageNum = ref(1)
const reviewPageSize = ref(10)
const reviewTotal = ref(0)

// Countdown
const now = ref(Date.now())
let clockTimer = null

onMounted(() => {
  loadBookings()
  clockTimer = setInterval(() => {
    now.value = Date.now()
    // 如有待支付订单到期，自动刷新列表
    if (bookings.value.some(b => b.status === 0 && b.payExpireTime && new Date(b.payExpireTime).getTime() <= now.value)) {
      loadBookings()
    }
  }, 1000)
})

// Payment state
const payDialogVisible = ref(false)
const paySuccessVisible = ref(false)
const payingOrder = ref(null)
const selectedPayType = ref(0)
const payStep = ref(1) // 1 = select method, 2 = QR code
const scanning = ref(false)
const scanProgress = ref(0)
const scanStatusText = ref('')
const qrCanvas = ref(null)

// Review state
const reviewDialogVisible = ref(false)
const reviewingOrder = ref(null)
const reviewForm = ref({ rating: 5, comment: '' })
const submitReviewLoading = ref(false)
const reviewedBookingIds = ref(new Set())

// Detail Dialog State
const detailDialogVisible = ref(false)
const detailOrder = ref(null)

function openDetailDialog(item) {
  detailOrder.value = item
  detailDialogVisible.value = true
}

const statusLabel = (s) => ({ 0: '待支付', 1: '已支付', 2: '已核销', 3: '已取消', 4: '退款中', 5: '已退款', 6: '已过期' }[s] || '未知')
const statusTag = (s) => ({ 0: 'warning', 1: '', 2: 'success', 3: 'info', 4: 'danger', 5: 'info', 6: 'info' }[s] || '')

function formatDate(dateStr) {
  if (!dateStr) return ''
  const d = new Date(dateStr)
  if (isNaN(d.getTime())) return dateStr
  const pad = n => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`
}

onUnmounted(() => { if (clockTimer) clearInterval(clockTimer) })

function getCountdown(item) {
  if (!item.payExpireTime) return null
  const diff = new Date(item.payExpireTime).getTime() - now.value
  if (diff <= 0) return null
  const m = Math.floor(diff / 60000)
  const s = Math.floor((diff % 60000) / 1000)
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function isUrgent(item) {
  if (!item.payExpireTime) return false
  return new Date(item.payExpireTime).getTime() - now.value < 120000
}



async function loadBookings() {
  loading.value = true
  try {
    const params = {
      pageNum: pageNum.value,
      pageSize: pageSize.value
    }
    if (activeTab.value !== 'all') params.status = activeTab.value
    
    const res = await myBookings(params)
    bookings.value = res.rows || []
    total.value = res.total || 0
    // 同时加载用户评价，标记已评价的订单
    loadReviewedIds()
  } catch (e) {
    console.error('加载订单失败', e)
  } finally {
    loading.value = false
  }
}

async function loadReviewedIds() {
  try {
    const res = await listMyReview({ pageSize: 200 })
    const ids = (res.rows || []).map(r => r.bookingId)
    reviewedBookingIds.value = new Set(ids)
  } catch (e) {
    // 未登录用户没有评价数据，忽略错误
  }
}

function handleTabChange() {
  pageNum.value = 1
  reviewPageNum.value = 1
  if (activeTab.value === 'reviews') {
    loadMyReviews()
  } else {
    loadBookings()
  }
}

function handleSizeChange(val) {
  pageSize.value = val
  loadBookings()
}

function handleCurrentChange(val) {
  pageNum.value = val
  loadBookings()
}

async function loadMyReviews() {
  loading.value = true
  try {
    const res = await listMyReview({ pageSize: 100 })
    myReviews.value = res.rows || []
  } catch (e) {
    console.error('加载评价失败', e)
  } finally {
    loading.value = false
  }
}

async function handleCancel(item) {
  try {
    const confirmMsg = '确定要取消该订单吗？取消后不可恢复。'
      
    await ElMessageBox.confirm(confirmMsg, '取消订单', {
      dangerouslyUseHTMLString: true,
      confirmButtonText: '确定取消',
      cancelButtonText: '再想想',
      type: 'warning'
    })

    await cancelBooking(item.bookingId, { cancelReason: '用户主动取消' })
    ElMessage.success('订单已取消')
    loadBookings()
  } catch (e) {
    if (e !== 'cancel') {
      ElMessage.error('取消失败')
    }
  }
}

function showCode(item) {
  ElMessageBox.alert(
    `<div style="text-align:center;font-size:36px;font-weight:800;letter-spacing:8px;color:#2563EB;">${item.checkInCode}</div>`,
    '核销码',
    { dangerouslyUseHTMLString: true, confirmButtonText: '关闭' }
  )
}

// ===== Payment Flow =====
function openPayDialog(item) {
  payingOrder.value = item
  payDialogVisible.value = true
}

function onPayDialogClosed() {
  scanning.value = false
  scanProgress.value = 0
  payStep.value = 1
}

function goToStep2() {
  payStep.value = 2
  nextTick(() => { drawQRCode() })
}

// Generate a realistic-looking fake QR code on canvas
function drawQRCode() {
  const canvas = qrCanvas.value
  if (!canvas) return
  const ctx = canvas.getContext('2d')
  const size = 200
  const cellSize = 5
  const modules = size / cellSize

  // Seed from booking number for consistency
  const seed = payingOrder.value?.bookingNo || 'default'
  let hash = 0
  for (let i = 0; i < seed.length; i++) {
    hash = ((hash << 5) - hash) + seed.charCodeAt(i)
    hash |= 0
  }

  // Simple seeded random
  const rand = () => {
    hash = (hash * 1103515245 + 12345) & 0x7FFFFFFF
    return (hash % 100) / 100
  }

  // Brand colors
  const isWechat = selectedPayType.value === 0
  const fgColor = isWechat ? '#07C160' : '#1677FF'

  ctx.clearRect(0, 0, size, size)
  ctx.fillStyle = '#ffffff'
  ctx.fillRect(0, 0, size, size)

  // Draw QR-like pattern
  ctx.fillStyle = fgColor
  for (let row = 0; row < modules; row++) {
    for (let col = 0; col < modules; col++) {
      // Finder patterns (top-left, top-right, bottom-left)
      if (isFinderPattern(row, col, modules)) {
        ctx.fillRect(col * cellSize, row * cellSize, cellSize, cellSize)
        continue
      }
      // Random data modules
      if (rand() > 0.5) {
        ctx.fillRect(col * cellSize, row * cellSize, cellSize, cellSize)
      }
    }
  }

  // Draw finder pattern borders (the 3 corner squares)
  drawFinderSquare(ctx, 0, 0, cellSize, fgColor)
  drawFinderSquare(ctx, (modules - 7) * cellSize, 0, cellSize, fgColor)
  drawFinderSquare(ctx, 0, (modules - 7) * cellSize, cellSize, fgColor)

  // Center logo
  const logoSize = 24
  const logoX = (size - logoSize) / 2
  ctx.fillStyle = '#ffffff'
  ctx.beginPath()
  ctx.roundRect(logoX - 4, logoX - 4, logoSize + 8, logoSize + 8, 6)
  ctx.fill()
  ctx.fillStyle = fgColor
  ctx.font = 'bold 18px Arial'
  ctx.textAlign = 'center'
  ctx.textBaseline = 'middle'
  ctx.fillText(isWechat ? '微' : '支', size / 2, size / 2)
}

function isFinderPattern(row, col, modules) {
  // Top-left 7x7
  if (row < 7 && col < 7) return true
  // Top-right 7x7
  if (row < 7 && col >= modules - 7) return true
  // Bottom-left 7x7
  if (row >= modules - 7 && col < 7) return true
  return false
}

function drawFinderSquare(ctx, x, y, cellSize, color) {
  const s = cellSize * 7
  // Outer border
  ctx.fillStyle = color
  ctx.fillRect(x, y, s, s)
  // White inner
  ctx.fillStyle = '#ffffff'
  ctx.fillRect(x + cellSize, y + cellSize, s - cellSize * 2, s - cellSize * 2)
  // Core square
  ctx.fillStyle = color
  ctx.fillRect(x + cellSize * 2, y + cellSize * 2, s - cellSize * 4, s - cellSize * 4)
}

async function simulateScan() {
  scanning.value = true
  scanProgress.value = 0
  scanStatusText.value = '等待扫码...'

  // Phase 1: Waiting for scan (0-30%)
  await animateProgress(0, 30, 800)
  scanStatusText.value = '已扫码，等待确认支付...'

  // Phase 2: Confirming (30-70%)
  await animateProgress(30, 70, 1000)
  scanStatusText.value = '支付处理中...'

  // Phase 3: Processing (70-90%)
  await animateProgress(70, 90, 600)

  // Call actual API
  try {
    await payBooking(payingOrder.value.bookingId, selectedPayType.value)
    scanStatusText.value = '支付成功！'
    await animateProgress(90, 100, 300)

    // Show success
    payDialogVisible.value = false
    ElMessage.success('支付成功')
    paySuccessVisible.value = true
  } catch (e) {
    scanning.value = false
    ElMessage.error('支付失败：' + (e.msg || e.message || '请稍后重试'))
  }
}

function animateProgress(from, to, duration) {
  return new Promise(resolve => {
    const start = Date.now()
    const tick = () => {
      const elapsed = Date.now() - start
      const pct = Math.min(elapsed / duration, 1)
      scanProgress.value = Math.round(from + (to - from) * pct)
      if (pct < 1) {
        requestAnimationFrame(tick)
      } else {
        resolve()
      }
    }
    requestAnimationFrame(tick)
  })
}

// ===== Review Flow =====
function openReviewDialog(item) {
  reviewingOrder.value = item
  reviewForm.value = { rating: 5, comment: '' }
  reviewDialogVisible.value = true
}

async function submitReview() {
  if (!reviewForm.value.comment.trim()) {
    return ElMessage.warning('评价内容不能为空')
  }
  submitReviewLoading.value = true
  try {
    await reviewBooking({
      bookingId: reviewingOrder.value.bookingId,
      rating: reviewForm.value.rating,
      comment: reviewForm.value.comment
    })
    ElMessage.success('评价成功！感谢您的反馈')
    reviewDialogVisible.value = false
    // 将该订单的 bookingId 加入已评价集合，隐藏按鈕
    reviewedBookingIds.value = new Set([...reviewedBookingIds.value, reviewingOrder.value.bookingId])
    loadBookings()
  } catch (e) {
    ElMessage.error(e.msg || '评价提交失败')
  } finally {
    submitReviewLoading.value = false
  }
}
</script>

<style scoped>
.booking-list-container {
  max-width: 800px;
  margin: 0 auto;
  padding: 24px 20px;
}

.page-title {
  font-size: 24px;
  font-weight: 800;
  margin: 0 0 20px 0;
  color: var(--text-main);
}

.booking-card {
  margin-bottom: 16px;
  border-radius: var(--radius-lg);
  transition: box-shadow 0.2s;
}

.booking-card:hover {
  box-shadow: 0 4px 12px rgba(0,0,0,0.08); /* slight enhancement */
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 30px;
  padding-bottom: 20px;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.booking-no { font-weight: 600; color: var(--text-main); }
.booking-time { color: var(--text-secondary); font-size: 13px; }
.court-name-tag { font-size: 12px; color: var(--text-secondary); background: #f0f4ff; padding: 2px 8px; border-radius: 10px; }
.ml5 { margin-left: 5px; }

/* ===== Review Display ===== */
.review-display {
  padding: 4px 0;
}
.review-score-row {
  margin-bottom: 10px;
}
.review-comment {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  font-size: 14px;
  color: var(--text-main);
  background: #f8f9fa;
  border-radius: 8px;
  padding: 10px 14px;
  margin-bottom: 12px;
  line-height: 1.6;
}
.review-reply {
  border-left: 3px solid #409EFF;
  padding: 10px 14px;
  background: #f0f7ff;
  border-radius: 0 8px 8px 0;
  margin-top: 8px;
}
.reply-label {
  font-weight: 600;
  color: #2563EB;
  font-size: 13px;
  margin-bottom: 4px;
}
.reply-content {
  font-size: 14px;
  color: var(--text-main);
  line-height: 1.6;
}
.reply-time {
  font-size: 12px;
  color: var(--text-secondary);
  margin-top: 6px;
}
.no-reply {
  display: flex;
  align-items: center;
  gap: 6px;
  color: var(--text-secondary);
  font-size: 13px;
  margin-top: 8px;
  padding: 8px 12px;
  background: #fafafa;
  border-radius: 6px;
  border: 1px dashed #e0e0e0;
}

.info-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px 24px;
}

.info-grid p {
  margin: 0;
  color: var(--text-secondary);
  font-size: 14px;
}

.amount { color: #EF4444; font-weight: 700; font-size: 16px; }

.card-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin-top: 16px;
  padding-top: 12px;
  border-top: 1px solid var(--border-color);
}

/* ===== Countdown Bar ===== */
.countdown-bar {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #FFF7ED;
  border: 1px solid #FED7AA;
  border-radius: 8px;
  padding: 8px 14px;
  margin: 8px 0;
  font-size: 13px;
  color: #92400E;
}

.countdown-label {
  color: #78350F;
}

.countdown-time {
  font-size: 16px;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
  color: #EA580C;
  min-width: 46px;
  text-align: center;
}

.countdown-time.is-urgent {
  color: #DC2626;
  animation: urgent-pulse 0.8s ease-in-out infinite;
}

@keyframes urgent-pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

/* ===== Payment Step 1 ===== */
.pay-order-info {
  background: #F8FAFC;
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 20px;
}

.pay-info-row {
  display: flex;
  justify-content: space-between;
  padding: 6px 0;
  font-size: 14px;
  color: #64748b;
}

.pay-amount-row {
  border-top: 1px dashed #e2e8f0;
  margin-top: 8px;
  padding-top: 10px;
  font-weight: 700;
  color: #1e293b;
}

.pay-amount { color: #EF4444; font-size: 20px; font-weight: 800; }

.pay-method-section h4 {
  font-size: 15px;
  font-weight: 600;
  color: #1e293b;
  margin: 0 0 12px;
}

.pay-method-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.pay-method-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 16px;
  border: 2px solid #e2e8f0;
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.pay-method-item:hover { border-color: #93c5fd; background: #fafbfc; }
.pay-method-item.is-active { border-color: #2563EB; background: #EFF6FF; }

.radio-circle {
  width: 18px;
  height: 18px;
  border-radius: 50%;
  border: 2px solid #cbd5e1;
  flex-shrink: 0;
  position: relative;
  transition: all 0.2s;
}

.radio-circle.checked {
  border-color: #2563EB;
}

.radio-circle.checked::after {
  content: '';
  position: absolute;
  top: 3px;
  left: 3px;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #2563EB;
}

.pay-icon { flex-shrink: 0; }

.pay-method-text {
  font-size: 15px;
  font-weight: 600;
  color: #1e293b;
}

/* ===== Payment Step 2: QR Code ===== */
.pay-step2 {
  text-align: center;
}

.qr-brand-bar {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 10px;
  border-radius: 10px 10px 0 0;
  font-weight: 700;
  font-size: 16px;
  color: #fff;
}

.qr-brand-bar.wechat-brand { background: linear-gradient(135deg, #07C160, #06AD56); }
.qr-brand-bar.alipay-brand { background: linear-gradient(135deg, #1677FF, #1060D0); }

.qr-brand-icon { font-size: 22px; }

.qr-area {
  border: 2px solid;
  border-top: none;
  border-radius: 0 0 10px 10px;
  padding: 24px;
  margin-bottom: 16px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
}

.qr-area.wechat-qr {
  border-color: #d1fae5;
  background: linear-gradient(180deg, #f0fdf4, #ffffff);
}

.qr-area.alipay-qr {
  border-color: #bfdbfe;
  background: linear-gradient(180deg, #eff6ff, #ffffff);
}

.qr-canvas {
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.08);
}

.qr-amount {
  font-size: 28px;
  font-weight: 800;
  color: #EF4444;
}

.qr-tip {
  font-size: 14px;
  color: #64748b;
  margin-bottom: 16px;
}

.scan-action { margin-top: 4px; }

.scan-btn {
  width: 200px;
  font-weight: 700;
}

.scanning-status {
  padding: 12px 20px;
}

.scan-progress {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  font-size: 14px;
  color: #475569;
  margin-bottom: 12px;
}

/* ===== Payment Success ===== */
.pay-success-content { text-align: center; padding: 8px 0; }

.pay-success-anim { margin-bottom: 16px; }

.checkmark-circle {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 72px;
  height: 72px;
  border-radius: 50%;
  animation: popIn 0.4s ease-out;
}

.checkmark-circle.wechat-success {
  background: #ECFDF5;
  color: #07C160;
}

.checkmark-circle.alipay-success {
  background: #EFF6FF;
  color: #1677FF;
}

@keyframes popIn {
  0% { transform: scale(0); opacity: 0; }
  60% { transform: scale(1.15); }
  100% { transform: scale(1); opacity: 1; }
}

.pay-success-msg {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
  margin-bottom: 4px;
}

.pay-success-amount {
  font-size: 24px;
  font-weight: 800;
  color: #EF4444;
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
}

/* ===== Review Form ===== */
.review-form {
  padding: 10px 0;
}

.review-target {
  background: #F8FAFC;
  padding: 12px 16px;
  border-radius: 8px;
  margin-bottom: 24px;
  font-size: 14px;
  color: #475569;
}

.review-target strong {
  color: #1e293b;
  font-weight: 600;
}
</style>
