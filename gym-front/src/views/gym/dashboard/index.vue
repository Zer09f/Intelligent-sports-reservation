<template>
  <div class="dashboard-container">
    
    <!-- Stats Cards -->
    <el-row :gutter="24">
      <el-col :span="6" v-for="stat in stats" :key="stat.title">
        <el-card class="stat-card" shadow="hover" :body-style="{ padding: '24px' }">
          <div class="stat-content">
            <div class="stat-info">
              <p class="stat-title">{{ stat.title }}</p>
              <h3 class="stat-value">{{ stat.value }}</h3>
            </div>
            <div class="stat-icon" :style="{ background: stat.bg }">
              <span style="font-size: 24px;">{{ stat.emoji }}</span>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- Quick Stats Table + Ranking -->
    <el-row :gutter="24" style="margin-top: 24px;">
      <el-col :span="16">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span>近7天统计</span>
            </div>
          </template>
          <el-table :data="dailyList" stripe v-loading="loading" size="small">
            <el-table-column prop="statisticsDate" label="日期" width="120" />
            <el-table-column prop="venueName" label="场馆" min-width="160" show-overflow-tooltip />
            <el-table-column label="预约数" width="100" align="center">
              <template #default="{ row }">
                <span style="font-weight: 600;">{{ row.bookingCount || 0 }}</span>
              </template>
            </el-table-column>
            <el-table-column label="收入" width="120" align="right">
              <template #default="{ row }">
                <span style="color: #EF4444; font-weight: 600;">¥{{ row.revenue || 0 }}</span>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span>热门场馆排行</span>
            </div>
          </template>
          <div v-if="rankingData.length > 0" class="ranking-list">
            <div v-for="(item, idx) in rankingData" :key="item.venueName" class="ranking-item">
              <span class="ranking-num" :class="{ top: idx < 3 }">{{ idx + 1 }}</span>
              <span class="ranking-name">{{ item.venueName }}</span>
              <span class="ranking-count">{{ item.bookingCount }}单</span>
            </div>
          </div>
          <el-empty v-else description="暂无数据" :image-size="80" />
        </el-card>
      </el-col>
    </el-row>

    <!-- Pie Chart: Venue Revenue -->
    <el-row :gutter="24" style="margin-top: 24px;">
      <el-col :span="24">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span>各场馆收入占比</span>
            </div>
          </template>
          <div v-if="venueRevenueData.length > 0" ref="pieChartRef" class="pie-chart-container"></div>
          <el-empty v-else description="暂无收入数据" :image-size="80" />
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getDashboardStats, listDailyStats } from '@/api/gym/statistics'

const stats = ref([
  { title: '总场馆数', value: '--', emoji: '🏟️', bg: 'linear-gradient(135deg, #dbeafe, #93c5fd)' },
  { title: '今日预约', value: '--', emoji: '📋', bg: 'linear-gradient(135deg, #d1fae5, #6ee7b7)' },
  { title: '今日收入', value: '--', emoji: '💰', bg: 'linear-gradient(135deg, #fef3c7, #fde68a)' },
  { title: '总用户数', value: '--', emoji: '👥', bg: 'linear-gradient(135deg, #ede9fe, #c4b5fd)' },
])

const dailyList = ref([])
const rankingData = ref([])
const venueRevenueData = ref([])
const loading = ref(false)
const pieChartRef = ref(null)
let pieChartInstance = null

// 饼图配色
const PIE_COLORS = ['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#EC4899', '#14B8A6', '#F97316']

onMounted(() => {
  loadDashboard()
  loadDailyStats()
  window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  if (pieChartInstance) {
    pieChartInstance.dispose()
    pieChartInstance = null
  }
})

function handleResize() {
  if (pieChartInstance) pieChartInstance.resize()
}

async function loadDashboard() {
  try {
    const res = await getDashboardStats()
    const d = res.data || res
    if (d) {
      stats.value[0].value = d.totalVenues ?? '--'
      stats.value[1].value = d.todayBookings ?? '--'
      stats.value[2].value = d.todayRevenue != null ? '¥' + d.todayRevenue : '--'
      stats.value[3].value = d.totalUsers ?? '--'
    }
    // 排行数据
    if (d.venueRanking) {
      rankingData.value = d.venueRanking
    }
    // 饼图数据
    if (d.venueRevenue && d.venueRevenue.length > 0) {
      venueRevenueData.value = d.venueRevenue
      await nextTick()
      renderPieChart()
    }
  } catch (e) {
    console.error('加载仪表盘数据失败', e)
  }
}

async function loadDailyStats() {
  loading.value = true
  try {
    const res = await listDailyStats({ pageSize: 20 })
    dailyList.value = res.rows || []
    // 从每日统计提取排行（如果仪表盘接口没返回排行）
    if (rankingData.value.length === 0 && dailyList.value.length > 0) {
      const map = new Map()
      dailyList.value.forEach(item => {
        const name = item.venueName || '未知'
        if (!map.has(name)) map.set(name, 0)
        map.set(name, map.get(name) + (item.bookingCount || 0))
      })
      rankingData.value = Array.from(map.entries())
        .map(([venueName, bookingCount]) => ({ venueName, bookingCount }))
        .sort((a, b) => b.bookingCount - a.bookingCount)
        .slice(0, 5)
    }
  } catch (e) {
    console.error('加载每日统计失败', e)
  } finally {
    loading.value = false
  }
}

function renderPieChart() {
  if (!pieChartRef.value) return
  if (pieChartInstance) pieChartInstance.dispose()

  pieChartInstance = echarts.init(pieChartRef.value)

  const chartData = venueRevenueData.value.map((item, idx) => ({
    name: item.venueName,
    value: Number(item.totalRevenue) || 0,
    itemStyle: { color: PIE_COLORS[idx % PIE_COLORS.length] }
  }))

  const total = chartData.reduce((sum, d) => sum + d.value, 0)

  const option = {
    tooltip: {
      trigger: 'item',
      formatter: (params) => {
        return `<strong>${params.name}</strong><br/>收入: ¥${params.value}<br/>占比: ${params.percent}%`
      }
    },
    legend: {
      orient: 'vertical',
      right: '5%',
      top: 'center',
      textStyle: { fontSize: 13, color: '#475569' },
      formatter: (name) => {
        const item = chartData.find(d => d.name === name)
        if (item) {
          const pct = total > 0 ? ((item.value / total) * 100).toFixed(1) : '0.0'
          return `${name}  ¥${item.value}  (${pct}%)`
        }
        return name
      }
    },
    series: [{
      type: 'pie',
      radius: ['40%', '70%'],
      center: ['35%', '50%'],
      avoidLabelOverlap: true,
      padAngle: 2,
      itemStyle: {
        borderRadius: 6,
        borderColor: '#fff',
        borderWidth: 2
      },
      label: {
        show: false
      },
      emphasis: {
        label: {
          show: true,
          fontSize: 16,
          fontWeight: 'bold',
          formatter: '{b}\n¥{c}'
        },
        itemStyle: {
          shadowBlur: 10,
          shadowOffsetX: 0,
          shadowColor: 'rgba(0, 0, 0, 0.2)'
        }
      },
      data: chartData
    }]
  }

  pieChartInstance.setOption(option)
}
</script>

<style scoped>
.dashboard-container { padding: 4px; }

.page-title {
  font-size: 22px;
  font-weight: 700;
  color: #1E293B;
  margin: 0 0 20px 0;
}

.stat-card {
  border-radius: 16px;
  border: 1px solid #E2E8F0;
}

.stat-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.stat-title {
  color: #64748B;
  font-size: 14px;
  margin: 0 0 8px 0;
}

.stat-value {
  font-size: 28px;
  font-weight: 800;
  color: #1E293B;
  margin: 0;
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.chart-card {
  border-radius: 16px;
  border: 1px solid #E2E8F0;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.ranking-list { padding: 4px 0; }

.ranking-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 4px;
  border-bottom: 1px solid #F1F5F9;
}

.ranking-item:last-child { border-bottom: none; }

.ranking-num {
  width: 24px;
  height: 24px;
  border-radius: 6px;
  background: #F1F5F9;
  color: #64748B;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 700;
  flex-shrink: 0;
}

.ranking-num.top {
  background: linear-gradient(135deg, #2563EB, #3B82F6);
  color: #fff;
}

.ranking-name {
  flex: 1;
  font-size: 14px;
  color: #1E293B;
  font-weight: 500;
}

.ranking-count {
  font-size: 14px;
  color: #64748B;
  font-weight: 600;
}

.pie-chart-container {
  width: 100%;
  height: 360px;
}
</style>
