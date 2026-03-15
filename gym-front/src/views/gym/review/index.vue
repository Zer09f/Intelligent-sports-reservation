<template>
  <div class="app-container">
    <!-- Top Section (Venue Search & List) -->
    <div class="venue-showcase">
      <div class="header-tools">
        <h2 class="module-title">场馆评价管理</h2>
        <div class="search-wrap">
          <el-input
            v-model="searchKeyword"
            placeholder="请输入场馆名称进行搜索"
            class="venue-search"
            clearable
            @clear="handleVenueSearch"
            @keyup.enter="handleVenueSearch"
          >
            <template #append>
              <el-button @click="handleVenueSearch">
                <el-icon><Search /></el-icon> 搜索场馆
              </el-button>
            </template>
          </el-input>
        </div>
      </div>

      <!-- Category Categories nav -->
      <div class="category-nav">
        <div class="category-item" v-for="cat in categories" :key="cat.id" 
             :class="{ 'active': activeCategory === cat.id }"
             @click="filterByCategory(cat)">
          <div class="category-icon" :style="{ background: cat.gradient }">
            <span class="category-emoji">{{ cat.emoji }}</span>
          </div>
          <span class="category-label">{{ cat.name }}</span>
        </div>
      </div>

      <div class="venue-grid" v-loading="venueLoading">
        <el-empty v-if="venueList.length === 0" description="没有找到匹配的场馆" />
        <el-row :gutter="20" v-else>
          <el-col :span="6" :xs="24" :sm="12" :md="8" :lg="6" v-for="venue in venueList" :key="venue.venueId">
            <el-card shadow="hover" class="venue-card" @click="openReviewDrawer(venue)">
              <div class="venue-card-header">
                <el-tag :type="venue.status === '0' ? 'success' : 'info'" size="small">
                  {{ venue.status === '0' ? '营业中' : '休息中' }}
                </el-tag>
                <div v-if="venue.cover" class="venue-cover-image" :style="{ backgroundImage: 'url(' + venue.cover + ')' }"></div>
                <div v-else class="venue-type-icon">
                  <span class="venue-emoji">{{ venue.emoji }}</span>
                </div>
              </div>
              <div class="venue-card-body">
                <h3 class="venue-name">{{ venue.venueName }}</h3>
                <p class="venue-address">{{ venue.address || '暂无地址信息' }}</p>
                <div class="venue-meta">
                  <span>{{ venue.minPrice ? '¥' + venue.minPrice + ' 起' : '--' }}</span>
                </div>
              </div>
              <div class="venue-card-footer">
                点击管理评价 <el-icon><ArrowRight /></el-icon>
              </div>
            </el-card>
          </el-col>
        </el-row>

        <div class="pagination-container">
          <pagination
            v-show="venueTotal > 0"
            :total="venueTotal"
            v-model:page="venueQueryParams.pageNum"
            v-model:limit="venueQueryParams.pageSize"
            :page-sizes="[12, 24, 36, 48]"
            @pagination="getVenueList"
          />
        </div>
      </div>
    </div>

    <!-- Review Drawer/Dialog -->
    <el-drawer
      v-model="drawerVisible"
      :title="selectedVenue ? selectedVenue.venueName + ' - 评价列表' : '评价列表'"
      size="60%"
      direction="rtl"
      destroy-on-close
    >
      <div class="drawer-content">
        <!-- Review Filters inside Drawer -->
        <el-form :model="reviewQueryParams" ref="reviewQueryRef" :inline="true" v-show="showSearch">
          <el-form-item label="用户昵称" prop="nickName">
            <el-input v-model="reviewQueryParams.nickName" placeholder="用户昵称" clearable @keyup.enter="handleReviewSearch" style="width: 140px;" />
          </el-form-item>
          <el-form-item label="评分" prop="rating">
            <el-select v-model="reviewQueryParams.rating" placeholder="评分" clearable style="width: 100px;">
              <el-option label="5星" value="5" />
              <el-option label="4星" value="4" />
              <el-option label="3星" value="3" />
              <el-option label="2星" value="2" />
              <el-option label="1星" value="1" />
            </el-select>
          </el-form-item>
          <el-form-item label="状态" prop="status">
            <el-select v-model="reviewQueryParams.status" placeholder="状态" clearable style="width: 100px;">
              <el-option label="正常" value="0" />
              <el-option label="隐藏" value="1" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" icon="Search" @click="handleReviewSearch">搜索</el-button>
            <el-button icon="Refresh" @click="resetReviewSearch">重置</el-button>
          </el-form-item>
        </el-form>

        <el-row :gutter="10" class="mb8">
          <el-col :span="1.5">
            <el-button
              type="danger"
              plain
              icon="Delete"
              :disabled="multiple"
              @click="handleDelete"
              v-hasPermi="['gym:review:remove']"
            >批量删除</el-button>
          </el-col>
          <right-toolbar v-model:showSearch="showSearch" @queryTable="getReviewList"></right-toolbar>
        </el-row>

        <!-- Review Data Table -->
        <el-table v-loading="reviewLoading" :data="reviewList" @selection-change="handleSelectionChange">
          <el-table-column type="selection" width="55" align="center" />
          <el-table-column label="场地" align="center" width="100" prop="courtName" show-overflow-tooltip />
          <el-table-column label="用户" align="center" width="120">
            <template #default="scope">
              <div>{{ scope.row.nickName }}</div>
              <div style="font-size: 11px; color: #999">{{ scope.row.bookingNo }}</div>
            </template>
          </el-table-column>
          <el-table-column label="评分 / 内容" align="left" min-width="250">
            <template #default="scope">
              <el-rate v-model="scope.row.rating" disabled show-score text-color="#ff9900" style="margin-bottom: 5px; display: block;" />
              <div style="white-space: pre-wrap; word-break: break-all; font-size: 13px;">{{ scope.row.comment }}</div>
            </template>
          </el-table-column>
          <el-table-column label="状态" align="center" width="70">
            <template #default="scope">
              <el-switch
                v-model="scope.row.status"
                active-value="0"
                inactive-value="1"
                @change="handleStatusChange(scope.row)"
                v-hasPermi="['gym:review:edit']"
              ></el-switch>
            </template>
          </el-table-column>
          <el-table-column label="商家回复" align="left" min-width="150">
            <template #default="scope">
              <span v-if="scope.row.reply" style="color: #67c23a; font-size: 13px;">{{ scope.row.reply }}</span>
              <span v-else style="color: #909399; font-size: 12px;">未回复</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" align="center" width="120" class-name="small-padding fixed-width">
            <template #default="scope">
              <el-button link type="primary" icon="Edit" @click="handleReply(scope.row)" v-hasPermi="['gym:review:reply']">回复</el-button>
              <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['gym:review:remove']">删除</el-button>
            </template>
          </el-table-column>
        </el-table>

        <pagination
          v-show="reviewTotal > 0"
          :total="reviewTotal"
          v-model:page="reviewQueryParams.pageNum"
          v-model:limit="reviewQueryParams.pageSize"
          @pagination="getReviewList"
        />
      </div>
    </el-drawer>

    <!-- 回复评价对话框 -->
    <el-dialog :title="title" v-model="open" width="500px" append-to-body>
      <el-form ref="replyRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="用户评价">
          <div style="background: #f5f7fa; padding: 10px; border-radius: 4px; line-height: 1.5; color: #606266; font-size: 14px; width: 100%;">
            {{ form.comment }}
          </div>
        </el-form-item>
        <el-form-item label="商家回复" prop="reply">
          <el-input v-model="form.reply" type="textarea" :rows="4" placeholder="请填写回复内容，礼貌友好的回复能提升场馆形象..." maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Review">
import { ref, reactive, toRefs, getCurrentInstance, onMounted } from 'vue'
import { listReview, delReview, replyReview, changeReviewStatus, getReview } from "@/api/gym/review"
import { listVenue } from "@/api/gym/venue"
import { listSportType } from "@/api/gym/sportType"
import { Search, ArrowRight } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance()

// Predefined Categories
const categories = ref([
  { id: null, name: '全部', emoji: '🌟', gradient: 'linear-gradient(135deg, #f3e8ff, #d8b4fe)' }
])
const venueEmojis = ['🏸', '🏀', '🎾', '⚽', '🏓', '🏊']
const categoryGradients = [
  'linear-gradient(135deg, #dbeafe, #bfdbfe)',
  'linear-gradient(135deg, #fef3c7, #fde68a)',
  'linear-gradient(135deg, #d1fae5, #a7f3d0)',
  'linear-gradient(135deg, #e0e7ff, #c7d2fe)',
  'linear-gradient(135deg, #fce7f3, #fbcfe8)',
  'linear-gradient(135deg, #cffafe, #a5f3fc)',
]
const activeCategory = ref(null)

// Venue State
const venueList = ref([])
const venueLoading = ref(true)
const venueTotal = ref(0)
const searchKeyword = ref('')
const venueQueryParams = ref({
  pageNum: 1,
  pageSize: 12,
  venueName: undefined,
  sportTypeId: undefined
})

// Drawer State
const drawerVisible = ref(false)
const selectedVenue = ref(null)

// Review State
const reviewList = ref([])
const reviewLoading = ref(false)
const showSearch = ref(true)
const reviewTotal = ref(0)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)

const reviewQueryParams = ref({
  pageNum: 1,
  pageSize: 10,
  venueId: undefined,
  nickName: undefined,
  rating: undefined,
  status: undefined
})

// Reply Dialog State
const title = ref("")
const open = ref(false)
const data = reactive({
  form: {},
  rules: {
    reply: [
      { required: true, message: "回复内容不能为空", trigger: "blur" }
    ]
  }
})
const { form, rules } = toRefs(data)

/** Fetch Categories */
function loadCategories() {
  listSportType().then(res => {
    const dynamicCats = (res.data || []).map((item, index) => ({
      id: item.sportTypeId,
      name: item.typeName,
      emoji: venueEmojis[index % venueEmojis.length],
      gradient: categoryGradients[index % categoryGradients.length]
    }))
    categories.value = [
      { id: null, name: '全部', emoji: '🌟', gradient: 'linear-gradient(135deg, #f3e8ff, #d8b4fe)' },
      ...dynamicCats
    ]
  })
}

onMounted(() => {
  loadCategories()
  getVenueList()
})

/** Fetch Venues */
function getVenueList() {
  venueLoading.value = true
  listVenue(venueQueryParams.value).then(res => {
    venueList.value = (res.rows || []).map((v, i) => {
      const images = v.images ? v.images.split(',').filter(item => item && item.trim() !== "") : []
      const cover = images.length > 0 ? images[0] : ''
      return {
        ...v,
        emoji: venueEmojis[i % venueEmojis.length],
        cover: cover
      }
    })
    venueTotal.value = res.total || 0
    venueLoading.value = false
  }).catch(() => {
    venueLoading.value = false
  })
}

function handleVenueSearch() {
  activeCategory.value = null // reset category when manually searching
  venueQueryParams.value.sportTypeId = undefined
  venueQueryParams.value.venueName = searchKeyword.value
  venueQueryParams.value.pageNum = 1
  getVenueList()
}

function filterByCategory(cat) {
  activeCategory.value = cat.id
  searchKeyword.value = '' // clear search box when clicking category
  venueQueryParams.value.venueName = undefined
  venueQueryParams.value.sportTypeId = cat.id
  venueQueryParams.value.pageNum = 1
  getVenueList()
}

/** Open Drawer and Fetch Reviews for Venue */
function openReviewDrawer(venue) {
  selectedVenue.value = venue
  drawerVisible.value = true
  
  // Reset review query params but set venueId
  reviewQueryParams.value = {
    pageNum: 1,
    pageSize: 10,
    venueId: venue.venueId,
    nickName: undefined,
    rating: undefined,
    status: undefined
  }
  
  getReviewList()
}

/** Fetch Reviews */
function getReviewList() {
  if (!selectedVenue.value) return
  
  reviewLoading.value = true
  listReview(reviewQueryParams.value).then(response => {
    reviewList.value = response.rows
    reviewTotal.value = response.total
    reviewLoading.value = false
  }).catch(() => {
    reviewLoading.value = false
  })
}

function handleReviewSearch() {
  reviewQueryParams.value.pageNum = 1
  getReviewList()
}

function resetReviewSearch() {
  proxy.resetForm("reviewQueryRef")
  handleReviewSearch()
}

// 多选框选中数据
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.reviewId)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** 删除操作 */
function handleDelete(row) {
  const reviewIds = row.reviewId || ids.value
  proxy.$modal.confirm('是否确认删除所选评价数据？').then(function() {
    return delReview(reviewIds)
  }).then(() => {
    getReviewList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 状态修改 */
function handleStatusChange(row) {
  let text = row.status === "0" ? "显示" : "隐藏"
  proxy.$modal.confirm('确认要"' + text + '"该评价吗？').then(function() {
    return changeReviewStatus(row.reviewId, row.status)
  }).then(() => {
    proxy.$modal.msgSuccess(text + "成功")
  }).catch(function() {
    row.status = row.status === "0" ? "1" : "0"
  })
}

/** 回复操作 */
function handleReply(row) {
  form.value = {
    reviewId: null,
    comment: null,
    reply: null
  }
  if (proxy.$refs.replyRef) proxy.$refs.replyRef.resetFields()
  
  const reviewId = row.reviewId || ids.value[0]
  getReview(reviewId).then(response => {
    form.value = response.data
    title.value = "回复用户评价"
    open.value = true
  })
}

function submitForm() {
  proxy.$refs["replyRef"].validate(valid => {
    if (valid) {
      if (form.value.reviewId != null) {
        replyReview(form.value).then(response => {
          proxy.$modal.msgSuccess("回复成功")
          open.value = false
          getReviewList()
        })
      }
    }
  })
}

function cancel() {
  open.value = false
}
</script>

<style scoped>
.app-container {
  padding: 24px;
  background-color: #f5f7fa;
  min-height: calc(100vh - 84px);
}

.header-tools {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.module-title {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #303133;
}

.venue-search {
  width: 400px;
}

.venue-grid {
  min-height: 400px;
}

.venue-card {
  margin-bottom: 20px;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
  border: 1px solid #ebeef5;
}

.venue-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12) !important;
  border-color: #c6e2ff;
}

.venue-card :deep(.el-card__body) {
  padding: 0;
}

.venue-card-header {
  height: 120px;
  background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
}

.venue-card-header .el-tag {
  position: absolute;
  top: 10px;
  left: 10px;
}

.venue-type-icon {
  display: flex;
  align-items: center;
  justify-content: center;
}

.venue-cover-image {
  width: 100%;
  height: 100%;
  background-size: cover;
  background-position: center;
  transition: transform 0.5s ease;
}

.venue-card:hover .venue-cover-image {
  transform: scale(1.1);
}

.venue-emoji {
  font-size: 52px;
  filter: drop-shadow(0 2px 8px rgba(0,0,0,0.15));
}

.venue-card-body {
  padding: 16px;
}

/* Category Nav Styles */
.category-nav {
  display: flex;
  justify-content: center;
  flex-wrap: wrap;
  gap: 20px;
  margin-bottom: 30px;
  padding: 20px 0;
}

.category-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  transition: transform 0.2s ease;
}

.category-item:hover {
  transform: translateY(-4px);
}

.category-icon {
  width: 60px;
  height: 60px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 2px 10px rgba(0,0,0,0.05);
  transition: box-shadow 0.3s;
}

.category-item:hover .category-icon {
  box-shadow: 0 4px 15px rgba(0,0,0,0.1);
}

.category-item.active {
  transform: translateY(-5px);
}

.category-item.active .category-icon {
  box-shadow: 0 6px 16px rgba(0,0,0,0.15);
  border: 2px solid var(--el-color-primary);
}

.category-item.active .category-label {
  color: var(--el-color-primary);
  font-weight: 700;
}

.category-emoji { font-size: 28px; }

.category-label {
  font-size: 13px;
  font-weight: 600;
  color: #606266;
}

.venue-name {
  margin: 0 0 8px;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.venue-address {
  margin: 0 0 12px;
  font-size: 13px;
  color: #909399;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.venue-meta {
  font-size: 14px;
  color: #f56c6c;
  font-weight: 600;
}

.venue-card-footer {
  padding: 12px 16px;
  border-top: 1px solid #ebeef5;
  background: #fafafa;
  color: #409EFF;
  font-size: 13px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.venue-card:hover .venue-card-footer {
  background: #ecf5ff;
}

.pagination-container {
  display: flex;
  justify-content: flex-end;
  margin-top: 10px;
}

/* Drawer Styles */
.drawer-content {
  padding: 20px;
  height: 100%;
  overflow-y: auto;
}
</style>
