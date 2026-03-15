<template>
  <div class="venue-mgmt">
    <!-- Search / Filter Bar -->
    <div class="filter-bar">
      <div class="filter-left">
        <el-input v-model="searchName" placeholder="搜索场馆名称" prefix-icon="Search" clearable class="filter-item search-input" />
        <el-select v-model="filterType" placeholder="场馆类型" clearable class="filter-item select-input">
          <el-option label="综合场馆" :value="1" />
          <el-option label="独立场地" :value="2" />
        </el-select>
        <el-select v-model="filterStatus" placeholder="状态" clearable class="filter-item select-input">
          <el-option label="正常" value="0" />
          <el-option label="停用" value="1" />
          <el-option label="维修中" value="2" />
        </el-select>
        <el-button type="primary" plain @click="handleSearch" class="filter-item">
          <el-icon><search /></el-icon> 查询
        </el-button>
        <el-button @click="resetFilter" class="filter-item">
          <el-icon><refresh /></el-icon> 重置
        </el-button>
      </div>

      <!-- Move "New Venue" button here, align to the right -->
      <div class="header-action-right">
        <el-button type="primary" @click="openDialog(null)" v-hasPermi="['gym:venue:add']">
          <el-icon><plus /></el-icon> 新增场馆
        </el-button>
      </div>
    </div>

    <!-- Data Table -->
    <el-table :data="tableData" class="venue-table" stripe v-loading="loading">
      <el-table-column prop="venueName" label="场馆名称" min-width="180">
        <template #default="{ row }">
          <div class="venue-name-cell">
            <span class="name-text">{{ row.venueName }}</span>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="类型" width="120" align="center">
        <template #default="{ row }">
          <el-tag :type="row.venueType === 1 ? '' : 'warning'" size="small" effect="plain">
            {{ row.venueType === 1 ? '综合场馆' : '独立场地' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="运动类别" width="100" align="center">
        <template #default="{ row }">
          <el-tag v-if="row.sportTypeName" size="small" effect="light">
            {{ row.sportTypeName }}
          </el-tag>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column prop="address" label="地址" min-width="200" show-overflow-tooltip />
      <el-table-column prop="phone" label="联系电话" width="140" />
      <el-table-column label="营业时间" width="140" align="center">
        <template #default="{ row }">
          {{ row.openTime }} - {{ row.closeTime }}
        </template>
      </el-table-column>
      <el-table-column label="状态" width="100" align="center">
        <template #default="{ row }">
          <el-tag :type="statusTagType(row.status)" size="small" effect="dark">
            {{ statusLabel(row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="createTime" label="创建时间" width="165" />
      <el-table-column label="操作" width="180" fixed="right" align="center">
        <template #default="{ row }">
          <el-button link type="primary" size="small" @click="openDialog(row)" v-hasPermi="['gym:venue:edit']">
            <el-icon><edit /></el-icon> 编辑
          </el-button>
          <el-button link type="danger" size="small" @click="handleDelete(row)" v-hasPermi="['gym:venue:remove']">
            <el-icon><delete /></el-icon> 删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- Pagination -->
    <div class="pagination-wrap">
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        :page-sizes="[10, 20, 50]"
        layout="total, sizes, prev, pager, next"
        background
        small
        @current-change="loadList"
        @size-change="loadList"
      />
    </div>

    <!-- Add / Edit Dialog -->
    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑场馆' : '新增场馆'" width="640px" destroy-on-close>
      <el-form :model="form" label-width="100px" class="venue-form">
        <el-divider content-position="left">基础信息</el-divider>
        <el-form-item label="场馆名称" required>
          <el-input v-model="form.venueName" placeholder="请输入场馆名称" />
        </el-form-item>
        <el-form-item label="场馆类型" required>
          <el-radio-group v-model="form.venueType">
            <el-radio-button :label="1">
              综合场馆
            </el-radio-button>
            <el-radio-button :label="2">
              独立场地
            </el-radio-button>
          </el-radio-group>
          <div class="type-hint">
            <el-alert v-if="form.venueType === 1" type="info" :closable="false" show-icon>
              综合场馆下辖多个具体场地（如羽毛球馆含10片场地），需单独管理场地。
            </el-alert>
            <el-alert v-if="form.venueType === 2" type="warning" :closable="false" show-icon>
              独立场地即最小租用单位（如私人网球场），系统将自动创建默认场地。
            </el-alert>
          </div>
        </el-form-item>

        <el-form-item label="运动类别" required>
          <el-select v-model="form.sportTypeId" placeholder="请选择运动类别" style="width: 100%">
            <el-option
              v-for="item in sportTypeList"
              :key="item.sportTypeId"
              :label="item.typeName"
              :value="item.sportTypeId"
            />
          </el-select>
        </el-form-item>

        <!-- 独立场地：预约价格（新增和编辑都显示） -->
        <el-form-item v-if="form.venueType === 2" label="预约价格">
          <el-input-number v-model="form.priceDefault" :min="0" :precision="2" :step="10" style="width: 220px" />
          <span style="margin-left: 8px; color: var(--el-text-color-secondary); font-size: 13px;">元/小时</span>
        </el-form-item>

        <!-- 综合场馆新增：场地管理子表单 -->
        <template v-if="form.venueType === 1 && !isEdit">
          <el-divider content-position="left">场地管理</el-divider>
          <div class="courts-section">
            <div class="courts-header">
              <span class="courts-tip">综合场馆需要至少添加一个场地</span>
              <el-button type="primary" size="small" @click="addCourt">
                <el-icon><plus /></el-icon> 添加场地
              </el-button>
            </div>
            <div v-if="form.courts.length === 0" class="courts-empty">
              <el-empty description="暂无场地，请点击上方按钮添加" :image-size="60" />
            </div>
            <div v-for="(court, index) in form.courts" :key="index" class="court-card">
              <div class="court-card-header">
                <span class="court-index">场地 #{{ index + 1 }}</span>
                <el-button type="danger" link size="small" @click="removeCourt(index)">
                  <el-icon><delete /></el-icon> 移除
                </el-button>
              </div>
              <div class="court-card-body">
                <el-form-item label="场地名称" required class="court-field" label-width="70px">
                  <el-input v-model="court.courtName" placeholder="如：1号羽毛球场" />
                </el-form-item>
                <el-form-item label="场地编号" class="court-field" label-width="70px">
                  <el-input v-model="court.courtNumber" placeholder="如：A01" />
                </el-form-item>
                <el-form-item label="默认价格" class="court-field" label-width="70px">
                  <el-input-number v-model="court.priceDefault" :min="0" :precision="2" :step="10" placeholder="元/时" style="width: 100%" />
                </el-form-item>
              </div>
            </div>
          </div>
        </template>

        <!-- 编辑时：显示已有场地及价格（仅针对综合场馆，独立场馆直接在基础信息修改） -->
        <template v-if="isEdit && form.venueType === 1 && form.courts.length > 0">
          <el-divider content-position="left">场地价格管理</el-divider>
          <div class="courts-section">
            <div v-for="(court, index) in form.courts" :key="court.courtId || index" class="court-card">
              <div class="court-card-body">
                <el-form-item label="场地名称" class="court-field" label-width="70px">
                  <el-input v-model="court.courtName" />
                </el-form-item>
                <el-form-item label="场地编号" class="court-field" label-width="70px">
                  <el-input v-model="court.courtNumber" disabled />
                </el-form-item>
                <el-form-item label="预约价格" class="court-field" label-width="70px">
                  <el-input-number v-model="court.priceDefault" :min="0" :precision="2" :step="10" style="width: 100%" />
                </el-form-item>
              </div>
            </div>
          </div>
        </template>
        <el-form-item label="地址">
          <el-input v-model="form.address" placeholder="请输入详细地址" />
        </el-form-item>
        <el-form-item label="联系电话">
          <el-input v-model="form.phone" placeholder="请输入联系电话" />
        </el-form-item>
        <el-form-item label="场馆简介">
          <el-input v-model="form.intro" type="textarea" :rows="3" placeholder="请输入场馆简介" />
        </el-form-item>
        <el-form-item label="场馆图片">
          <ImageUpload v-model="form.images" :limit="5" action="/gym/video/uploadMedia" />
        </el-form-item>

        <el-divider content-position="left">运营设置</el-divider>
        <el-form-item label="营业时间">
          <div style="display: flex; align-items: center; gap: 12px;">
            <el-time-select v-model="form.openTime" :max-time="form.closeTime" placeholder="开始时间" start="06:00" step="00:30" end="23:00" />
            <span>至</span>
            <el-time-select v-model="form.closeTime" :min-time="form.openTime" placeholder="结束时间" start="06:00" step="00:30" end="23:30" />
          </div>
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio label="0">正常</el-radio>
            <el-radio label="1">停用</el-radio>
            <el-radio label="2">维修中</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="标签类别">
          <el-select
            v-model="form.tagsArray"
            multiple
            filterable
            allow-create
            default-first-option
            placeholder="请选择或输入标签（如：室内、空调）"
            style="width: 100%"
          >
            <el-option label="室内" value="室内" />
            <el-option label="室外" value="室外" />
            <el-option label="空调" value="空调" />
            <el-option label="停车场" value="停车场" />
            <el-option label="淋浴" value="淋浴" />
            <el-option label="储物柜" value="储物柜" />
            <el-option label="WiFi" value="WiFi" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取 消</el-button>
        <el-button type="primary" @click="handleSave">确 定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Search, Refresh, Edit, Delete } from '@element-plus/icons-vue'
import { listVenue, getVenue, addVenue, updateVenue, delVenue } from '@/api/gym/venue'
import { listSportType } from '@/api/gym/sportType'
import ImageUpload from '@/components/ImageUpload'

// --- Filter ---
const searchName = ref('')
const filterType = ref('')
const filterStatus = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const loading = ref(false)
const tableData = ref([])

const sportTypeList = ref([])

/** 查询运动类型列表 */
const getSportTypeList = () => {
  listSportType().then(res => {
    sportTypeList.value = res.data
  })
}

onMounted(() => {
  loadList()
  getSportTypeList()
})

async function loadList() {
  loading.value = true
  try {
    const params = {
      pageNum: currentPage.value,
      pageSize: pageSize.value,
    }
    if (searchName.value) params.venueName = searchName.value
    if (filterType.value !== '') params.venueType = filterType.value
    if (filterStatus.value !== '') params.status = filterStatus.value
    const res = await listVenue(params)
    tableData.value = res.rows || []
    total.value = res.total || 0
  } catch (e) {
    console.error('加载场馆列表失败', e)
  } finally {
    loading.value = false
  }
}

const handleSearch = () => { currentPage.value = 1; loadList() }
const resetFilter = () => {
  searchName.value = ''
  filterType.value = ''
  filterStatus.value = ''
  currentPage.value = 1
  loadList()
}

// --- Status Helpers ---
const statusLabel = (s) => ({ '0': '正常', '1': '停用', '2': '维修中' }[s] || '未知')
const statusTagType = (s) => ({ '0': 'success', '1': 'danger', '2': 'warning' }[s] || 'info')

// --- Dialog ---
const dialogVisible = ref(false)
const isEdit = ref(false)
const form = ref(getEmptyForm())

function getEmptyForm() {
  return { venueName: '', venueType: 1, sportTypeId: null, address: '', phone: '', intro: '', images: '', openTime: '09:00', closeTime: '22:00', status: '0', tags: '', tagsArray: [], courts: [], priceDefault: null }
}

const openDialog = async (row) => {
  if (row) {
    isEdit.value = true
    // 将 minPrice 赋值给 priceDefault 以便在基础信息中回显
    form.value = { 
      ...row, 
      priceDefault: row.minPrice, 
      tagsArray: row.tags ? row.tags.split(',') : [], 
      courts: [] 
    }
    // 编辑时加载已有场地列表
    try {
      const res = await getVenue(row.venueId)
      let list = res.courts || []
      // 兼容处理：确保 priceDefault 属性存在（防止后端返回 price_default 或 price）
      list.forEach(c => {
        // 统一处理兼容性
        const priceVal = c.priceDefault ?? c.price_default ?? c.price;
        c.priceDefault = (priceVal !== null && priceVal !== undefined) ? Number(priceVal) : 0;
      })
      form.value.courts = list
      
      // 如果是独立场地，且 form.priceDefault 目前还是空的，则尝试从加载到的第一个场地中提取价格
      if (form.value.venueType === 2 && (form.value.priceDefault === null || form.value.priceDefault === undefined) && list.length > 0) {
        form.value.priceDefault = list[0].priceDefault
      }
    } catch (e) {
      console.error('加载场地失败', e)
    }
  } else {
    isEdit.value = false
    form.value = getEmptyForm()
  }
  dialogVisible.value = true
}

// 新增模式下，类型切换时，独立场地清空场地列表
watch(() => form.value.venueType, (newType) => {
  if (!isEdit.value && newType === 2) {
    form.value.courts = []
  }
})

// --- 场地管理辅助方法 ---
const addCourt = () => {
  const idx = form.value.courts.length + 1
  form.value.courts.push({
    courtName: '',
    courtNumber: String(idx),
    priceDefault: 0,
    status: '0'
  })
}

const removeCourt = (index) => {
  form.value.courts.splice(index, 1)
}

const handleSave = async () => {
  if (!form.value.venueName) {
    ElMessage.warning('请输入场馆名称')
    return
  }
  // 综合场馆新增时，至少需要一个场地
  if (!isEdit.value && form.value.venueType === 1 && form.value.courts.length === 0) {
    ElMessage.warning('综合场馆至少需要添加一个场地')
    return
  }
  // 检查场地名称和价格不能为空
  if (!isEdit.value && form.value.venueType === 1) {
    const invalidCourt = form.value.courts.some(c => !c.courtName || (c.priceDefault === null || c.priceDefault === undefined))
    if (invalidCourt) {
      ElMessage.warning('请填写所有场地的名称和预约价格')
      return
    }
  }
  try {
    // 将多选数组转换回逗号分隔字符串
    form.value.tags = form.value.tagsArray ? form.value.tagsArray.join(',') : ''

    if (isEdit.value) {
      await updateVenue(form.value)
      ElMessage.success('场馆信息已更新')
    } else {
      await addVenue(form.value)
      const msg = form.value.venueType === 2
        ? '场馆创建成功，已自动绑定默认场地'
        : '场馆创建成功，已添加 ' + form.value.courts.length + ' 个场地'
      ElMessage.success(msg)
    }
    dialogVisible.value = false
    loadList()
  } catch (e) {
    ElMessage.error('操作失败: ' + (e.msg || e.message))
  }
}

const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm('确认删除场馆「' + row.venueName + '」？删除后不可恢复。', '删除确认', {
      confirmButtonText: '确认删除',
      cancelButtonText: '取消',
      type: 'warning',
    })
    await delVenue(row.venueId)
    ElMessage.success('已删除场馆: ' + row.venueName)
    loadList()
  } catch (e) {
    if (e !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}
</script>

<style scoped>
.venue-mgmt {
  padding: 4px;
}

.filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 20px;
  background: var(--bg-card);
  border-radius: var(--radius-lg);
  margin-bottom: 20px;
  border: 1px solid var(--border-color);
  box-shadow: var(--shadow-sm);
  flex-wrap: wrap;
  gap: 16px;
}

.filter-left {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  align-items: center;
}

.filter-item {
  margin-bottom: 0 !important; /* override default ruoyi margin */
}

.search-input {
  width: 240px;
}
.select-input {
  width: 160px;
}

.venue-table {
  border-radius: var(--radius-lg);
  overflow: hidden;
}

.venue-name-cell {
  display: flex;
  align-items: center;
  gap: 10px;
}

.name-text {
  font-weight: 600;
  color: var(--text-main);
}

.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 20px;
}

/* Dialog */
.venue-form .el-divider {
  margin: 24px 0 20px;
}

.type-hint {
  width: 100%;
  margin-top: 8px;
}

.type-hint .el-alert {
  padding: 6px 12px;
}

/* 场地子表单样式 */
.courts-section {
  padding: 0 0 8px;
}

.courts-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.courts-tip {
  font-size: 13px;
  color: var(--el-text-color-secondary);
}

.courts-empty {
  padding: 12px 0;
}

.court-card {
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 8px;
  padding: 12px 16px;
  margin-bottom: 12px;
  background: var(--el-fill-color-lighter);
  transition: box-shadow 0.2s;
}

.court-card:hover {
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
}

.court-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.court-index {
  font-weight: 600;
  font-size: 14px;
  color: var(--el-color-primary);
}

.court-card-body {
  display: grid;
  grid-template-columns: 1.2fr 1fr 1.5fr;
  gap: 16px;
}

.court-card-body .court-field {
  margin-bottom: 0;
}

.court-card-body .court-field :deep(.el-form-item__label) {
  font-size: 12px;
}
</style>
