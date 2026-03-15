<template>
  <div class="booking-mgmt">    <el-tabs v-model="activeTab" class="main-tabs" @tab-change="handleTabChange">
      <!-- Order List Tab -->
      <el-tab-pane label="订单列表" name="orders">
        <!-- Filter -->
        <div class="filter-bar">
          <el-input v-model="searchNo" placeholder="搜索订单号" clearable style="width: 200px;" />
          <el-input v-model="searchUser" placeholder="搜索手机号/邮箱" clearable style="width: 180px;" />
          <el-select v-model="filterStatus" placeholder="订单状态" clearable style="width: 140px;">
            <el-option label="待支付" :value="0" />
            <el-option label="已支付" :value="1" />
            <el-option label="已核销" :value="2" />
            <el-option label="已取消" :value="3" />
          </el-select>
          <el-button type="primary" plain @click="handleSearch">查询</el-button>
          <el-button @click="resetFilter">重置</el-button>
        </div>

        <!-- Table -->
        <el-table :data="orders" stripe v-loading="loading">
          <el-table-column prop="bookingNo" label="订单号" width="170" />
          <el-table-column prop="userPhone" label="用户手机" width="130" />
          <el-table-column prop="userEmail" label="用户邮箱" min-width="150" show-overflow-tooltip />
          <el-table-column prop="venueName" label="场馆" min-width="160" show-overflow-tooltip />
          <el-table-column prop="courtName" label="场地" width="110" />
          <el-table-column label="预约时段" min-width="220" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.bookingDate }} {{ row.startTime }}-{{ row.endTime }}
            </template>
          </el-table-column>
          <el-table-column label="金额" width="100" align="right">
            <template #default="{ row }">
              <span style="color: #EF4444; font-weight: 600;">¥{{ row.amount }}</span>
            </template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="{ row }">
              <el-tag :type="bookingStatusTag(row.status)" size="small" effect="dark">{{ bookingStatusLabel(row.status) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="createTime" label="下单时间" width="165" />
          <el-table-column label="操作" width="160" fixed="right" align="center">
            <template #default="{ row }">
              <el-button v-if="row.status === 1" link type="primary" size="small" @click="handleOpenVerify(row)" v-hasPermi="['gym:booking:edit']">核销</el-button>
              <el-button v-if="row.status === 0 || row.status === 1" link type="danger" size="small" @click="cancelOrder(row)" v-hasPermi="['gym:booking:edit']">取消</el-button>
            </template>
          </el-table-column>
        </el-table>

        <div class="pagination-wrap">
          <el-pagination
            v-model:current-page="currentPage"
            v-model:page-size="pageSize"
            :total="total"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            background
            small
            @current-change="loadOrders"
            @size-change="loadOrders"
          />
        </div>
      </el-tab-pane>

      <!-- To Be Verified List Tab -->
      <el-tab-pane label="待核销列表" name="toVerify">
         <el-table :data="toVerifyOrders" stripe v-loading="toVerifyLoading">
          <el-table-column prop="bookingNo" label="订单号" width="170" />
          <el-table-column prop="userPhone" label="用户手机" width="130" />
          <el-table-column prop="userEmail" label="用户邮箱" min-width="150" show-overflow-tooltip />
          <el-table-column prop="venueName" label="场馆" min-width="160" show-overflow-tooltip />
          <el-table-column prop="courtName" label="场地" width="110" />
          <el-table-column label="预约时段" min-width="220" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.bookingDate }} {{ row.startTime }}-{{ row.endTime }}
            </template>
          </el-table-column>
          <el-table-column label="金额" width="100" align="right">
            <template #default="{ row }">
              <span style="color: #EF4444; font-weight: 600;">¥{{ row.amount }}</span>
            </template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="{ row }">
              <el-tag type="" size="small" effect="dark">已支付</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="createTime" label="下单时间" width="165" />
          <el-table-column label="操作" width="100" fixed="right" align="center">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleOpenVerify(row)" v-hasPermi="['gym:booking:edit']">核销</el-button>
            </template>
          </el-table-column>
        </el-table>

        <div class="pagination-wrap">
          <el-pagination
            v-model:current-page="toVerifyCurrentPage"
            v-model:page-size="toVerifyPageSize"
            :total="toVerifyTotal"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            background
            small
            @current-change="loadToVerifyOrders"
            @size-change="loadToVerifyOrders"
          />
        </div>
      </el-tab-pane>

      <!-- Verify Tab -->
      <el-tab-pane label="扫码核销" name="verify">
        <div class="verify-section">
          <div class="verify-card">
            <el-icon :size="48" color="#2563EB"><circle-check-filled /></el-icon>
            <h3>核销码核销</h3>
            <p>请输入用户的核销码进行签到核销</p>
            <div class="verify-input">
              <el-input v-model="verifyCode" placeholder="请输入6位核销码" size="large" style="width: 280px;" maxlength="6" @keyup.enter="doVerify" />
              <el-button type="primary" size="large" @click="doVerify" v-hasPermi="['gym:booking:edit']">确认核销</el-button>
            </div>
          </div>
        </div>
      </el-tab-pane>
    </el-tabs>

    <!-- Verification Dialog -->
    <el-dialog
      v-model="verifyDialogVisible"
      title="核销确认"
      width="400px"
      destroy-on-close
    >
      <div v-if="currentBooking" class="verify-dialog-content">
        <div class="order-info">
          <p><span>订单号：</span>{{ currentBooking.bookingNo }}</p>
          <p><span>时段：</span>{{ currentBooking.bookingDate }} {{ currentBooking.startTime }}</p>
        </div>
        <div class="input-wrap">
          <p class="label">请输入核销码：</p>
          <el-input
            v-model="inputVerifyCode"
            placeholder="请输入6位核销码"
            maxlength="6"
            size="large"
            @keyup.enter="handleConfirmVerify"
          />
        </div>
      </div>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="verifyDialogVisible = false">取消</el-button>
          <el-button type="primary" :loading="verifying" @click="handleConfirmVerify">
            确认核销
          </el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { CircleCheckFilled } from '@element-plus/icons-vue'
import { listBooking, verifyBooking, checkInBooking, cancelBooking } from '@/api/gym/booking'

const activeTab = ref('orders')
const loading = ref(false)
const verifying = ref(false)

// Order List Data
const searchNo = ref('')
const searchUser = ref('')
const filterStatus = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const orders = ref([])

// To Verify List Data
const toVerifyOrders = ref([])
const toVerifyTotal = ref(0)
const toVerifyLoading = ref(false)
const toVerifyCurrentPage = ref(1)
const toVerifyPageSize = ref(10)

// Verification Logic
const verifyCode = ref('') // for independent verify tab
const verifyDialogVisible = ref(false)
const inputVerifyCode = ref('')
const currentBooking = ref(null)

let socket = null

function initWebSocket() {
  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  const url = `${protocol}//${window.location.host}/websocket/notice`
  
  socket = new WebSocket(url)
  
  socket.onmessage = (event) => {
    if (event.data === 'refresh_booking') {
      console.log('收到订单支付推送，正在刷新列表...')
      refreshLists()
    }
  }
  
  socket.onclose = () => {
    console.log('WebSocket 连接已关闭')
  }
  
  socket.onerror = (err) => {
    console.error('WebSocket 发生错误:', err)
  }
}

onMounted(() => {
  loadOrders()
  initWebSocket()
})

onUnmounted(() => {
  if (socket) {
    socket.close()
  }
})

const handleTabChange = (name) => {
  if (name === 'orders') {
    loadOrders()
  } else if (name === 'toVerify') {
    loadToVerifyOrders()
  }
}

async function loadOrders() {
  loading.value = true
  try {
    const params = {
      pageNum: currentPage.value,
      pageSize: pageSize.value,
    }
    if (searchNo.value) params.bookingNo = searchNo.value
    if (searchUser.value) params.userPhone = searchUser.value
    if (filterStatus.value !== '') params.status = filterStatus.value
    const res = await listBooking(params)
    orders.value = res.rows || []
    total.value = res.total || 0
  } catch (e) {
    console.error('加载订单列表失败', e)
  } finally {
    loading.value = false
  }
}

async function loadToVerifyOrders() {
  toVerifyLoading.value = true
  try {
    const params = {
      pageNum: toVerifyCurrentPage.value,
      pageSize: toVerifyPageSize.value,
      status: 1 // Fixed to 'Paid'
    }
    const res = await listBooking(params)
    toVerifyOrders.value = res.rows || []
    toVerifyTotal.value = res.total || 0
  } catch (e) {
    console.error('加载待核销列表失败', e)
  } finally {
    toVerifyLoading.value = false
  }
}

const handleSearch = () => { currentPage.value = 1; loadOrders() }
const resetFilter = () => {
  searchNo.value = ''
  searchUser.value = ''
  filterStatus.value = ''
  currentPage.value = 1
  loadOrders()
}

const bookingStatusLabel = (s) => ({
  0: '待支付', 1: '已支付', 2: '已核销', 3: '已取消',
  4: '退款中', 5: '已退款', 6: '已过期'
}[s])
const bookingStatusTag = (s) => ({
  0: 'warning', 1: '', 2: 'success', 3: 'info',
  4: 'warning', 5: 'danger', 6: 'info'
}[s])

// Open Verification Dialog
const handleOpenVerify = (row) => {
  currentBooking.value = row
  inputVerifyCode.value = ''
  verifyDialogVisible.value = true
}

// Verification Process (From Dialog)
const handleConfirmVerify = async () => {
  if (!inputVerifyCode.value || inputVerifyCode.value.length < 6) {
    ElMessage.warning('请输入完整的6位核销码')
    return
  }

  verifying.value = true
  try {
    // 1. Verify Code first
    const verifyRes = await verifyBooking(inputVerifyCode.value.toUpperCase())
    if (verifyRes.data && verifyRes.data.bookingId === currentBooking.value.bookingId) {
      // 2. Perform Check-in
      await checkInBooking(currentBooking.value.bookingId)
      ElMessage.success('核销成功')
      verifyDialogVisible.value = false
      refreshLists()
    } else {
      ElMessage.error('核销码无效或不匹配此订单')
    }
  } catch (e) {
    ElMessage.error(e.msg || '核销失败')
  } finally {
    verifying.value = false
  }
}

const refreshLists = () => {
  loadOrders()
  loadToVerifyOrders()
}

const cancelOrder = (row) => {
  ElMessageBox.confirm(`确认取消订单 ${row.bookingNo}？`, '取消确认', { type: 'warning' }).then(async () => {
    try {
      await cancelBooking(row.bookingId, { cancelReason: '管理员取消' })
      ElMessage.success('订单已取消')
      refreshLists()
    } catch (e) {
      ElMessage.error('取消失败: ' + (e.msg || e.message))
    }
  }).catch(() => {})
}

// Independent Verification Tab Logic
const doVerify = async () => {
  if (!verifyCode.value || verifyCode.value.length < 6) {
    ElMessage.warning('请输入完整的6位核销码')
    return
  }
  try {
    const res = await verifyBooking(verifyCode.value.toUpperCase())
    if (res.data) {
      ElMessageBox.confirm(
        `订单信息：\n场馆: ${res.data.venueName || '—'}\n场地: ${res.data.courtName || '—'}\n时间: ${res.data.bookingDate || '—'}\n\n确认核销此订单？`,
        '核销确认',
        { type: 'info' }
      ).then(async () => {
        try {
          await checkInBooking(res.data.bookingId)
          ElMessage.success('核销成功！')
          verifyCode.value = ''
          refreshLists()
        } catch (e) {
          ElMessage.error('核销失败')
        }
      }).catch(() => {})
    } else {
      ElMessage.error('核销码无效或订单状态异常')
    }
  } catch (e) {
    ElMessage.error('核销码查询失败: ' + (e.msg || e.message))
  }
}
</script>

<style scoped>
.booking-mgmt { padding: 4px; }
.page-header { margin-bottom: 12px; }
.page-title { font-size: 22px; font-weight: 700; color: #1E293B; margin: 0; }

.filter-bar {
  display: flex; gap: 12px; align-items: center;
  padding: 16px 20px; background: #fff; border-radius: 12px;
  margin-bottom: 16px; border: 1px solid #E2E8F0;
}

.pagination-wrap { display: flex; justify-content: flex-end; margin-top: 16px; }

.verify-section {
  display: flex; justify-content: center; padding: 60px 0;
}

.verify-card {
  text-align: center; padding: 48px; background: #fff;
  border-radius: 16px; border: 1px solid #E2E8F0;
  box-shadow: 0 1px 3px rgb(0 0 0 / 0.05);
}

.verify-card h3 { font-size: 20px; margin: 16px 0 8px; color: #1E293B; }
.verify-card p { color: #64748B; margin: 0 0 28px; }
.verify-input { display: flex; gap: 12px; justify-content: center; }

.verify-dialog-content {
  padding: 10px 0;
}
.order-info {
  background: #F8FAFC;
  padding: 12px;
  border-radius: 8px;
  margin-bottom: 20px;
}
.order-info p { margin: 4px 0; color: #475569; font-size: 14px; }
.order-info span { font-weight: 600; color: #1E293B; }
.input-wrap .label { margin-bottom: 8px; font-weight: 600; color: #1E293B; }
</style>
