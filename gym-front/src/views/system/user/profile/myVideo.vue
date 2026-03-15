<template>
  <div class="my-video-container">
    <el-table v-loading="loading" :data="videoList" style="width: 100%">
      <el-table-column label="封面" align="center" width="120">
        <template #default="scope">
          <image-preview :src="scope.row.coverUrl" :width="80" :height="45" v-if="scope.row.coverUrl"/>
          <span v-else>无封面</span>
        </template>
      </el-table-column>
      <el-table-column label="视频标题" prop="title" show-overflow-tooltip min-width="150" />
      <el-table-column label="分类" align="center" prop="category" width="100" />
      <el-table-column label="播放量" align="center" prop="views" width="80" />
      <el-table-column label="状态" align="center" width="100">
        <template #default="scope">
          <el-tag type="warning" v-if="scope.row.status === 0">待审核</el-tag>
          <el-tag type="success" v-else-if="scope.row.status === 1">已通过</el-tag>
          <el-tag type="danger" v-else-if="scope.row.status === 2">已驳回</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="审核意见" prop="rejectReason" show-overflow-tooltip min-width="150">
        <template #default="scope">
          <span v-if="scope.row.status === 2" class="text-danger">{{ scope.row.rejectReason || '无' }}</span>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column label="发布时间" align="center" prop="createTime" width="160" />
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="100">
        <template #default="scope">
          <el-button link type="danger" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />
  </div>
</template>

<script setup name="MyVideo">
import { ref, onMounted } from 'vue';
import { listMyVideo, delVideo } from '@/api/gym/video';
import { ElMessage, ElMessageBox } from 'element-plus';

const loading = ref(true);
const videoList = ref([]);
const total = ref(0);

const queryParams = ref({
  pageNum: 1,
  pageSize: 10
});

const getList = () => {
  loading.value = true;
  listMyVideo(queryParams.value).then(response => {
    videoList.value = response.rows;
    total.value = response.total;
    loading.value = false;
  }).catch(() => {
    loading.value = false;
  });
};

const handleDelete = (row) => {
  ElMessageBox.confirm('是否确认删除标题为"' + row.title + '"的视频？', '警告', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(function() {
    return delVideo(row.videoId);
  }).then(() => {
    getList();
    ElMessage.success('删除成功');
  }).catch(() => {});
};

onMounted(() => {
  getList();
});
</script>

<style scoped>
.my-video-container {
  padding: 10px 0;
}
.text-danger {
  color: var(--el-color-danger);
}
</style>
