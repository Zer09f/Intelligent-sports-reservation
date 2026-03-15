<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="视频标题" prop="title">
        <el-input
          v-model="queryParams.title"
          placeholder="请输入标题"
          clearable
          style="width: 200px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="类型" prop="category">
        <el-select v-model="queryParams.category" placeholder="请选择类型" clearable style="width: 200px">
          <el-option label="羽毛球" value="羽毛球" />
          <el-option label="篮球" value="篮球" />
          <el-option label="网球" value="网球" />
          <el-option label="足球" value="足球" />
          <el-option label="乒乓球" value="乒乓球" />
          <el-option label="游泳" value="游泳" />
        </el-select>
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="审核状态" clearable style="width: 200px">
          <el-option label="待审核" :value="0" />
          <el-option label="已通过" :value="1" />
          <el-option label="已驳回" :value="2" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="primary"
          plain
          icon="Upload"
          @click="handleUpload"
          v-hasPermi="['gym:video:add']"
        >上传视频</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="videoList">
      <el-table-column label="视频ID" align="center" prop="videoId" width="80" />
      <el-table-column label="封面" align="center" width="100">
        <template #default="scope">
          <el-image
            v-if="scope.row.coverUrl"
            style="width: 60px; height: 40px; border-radius: 4px;"
            :src="scope.row.coverUrl"
            fit="cover"
            :preview-src-list="[scope.row.coverUrl]"
            preview-teleported
          />
          <span v-else>无</span>
        </template>
      </el-table-column>
      <el-table-column label="标题" align="center" prop="title" show-overflow-tooltip />
      <el-table-column label="分类" align="center" prop="category" width="90" />
      <el-table-column label="作者" align="center" prop="authorName" width="100" />
      <el-table-column label="观看数" align="center" prop="views" width="80" />
      <el-table-column label="上传时间" align="center" prop="createTime" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" width="100">
        <template #default="scope">
          <el-tag v-if="scope.row.status === 0" type="warning">待审核</el-tag>
          <el-tag v-else-if="scope.row.status === 1" type="success">已通过</el-tag>
          <el-tooltip v-else-if="scope.row.status === 2" effect="dark" :content="scope.row.rejectReason || '无理由'" placement="top">
            <el-tag type="danger" style="cursor: pointer;">已驳回</el-tag>
          </el-tooltip>
        </template>
      </el-table-column>
      <el-table-column label="驳回原因" align="center" prop="rejectReason" show-overflow-tooltip min-width="120">
        <template #default="scope">
          <span :style="{ color: scope.row.status === 2 ? '#F56C6C' : 'inherit' }">
            {{ scope.row.rejectReason || '-' }}
          </span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="280">
        <template #default="scope">
          <el-button
            v-if="scope.row.status === 0 || scope.row.status === 2"
            link
            type="success"
            icon="Check"
            @click="handleAudit(scope.row, 1)"
            v-hasPermi="['gym:video:audit']"
          >通过</el-button>
          <el-button
            v-if="scope.row.status === 0 || scope.row.status === 1"
            link
            type="danger"
            icon="Close"
            @click="handleAudit(scope.row, 2)"
            v-hasPermi="['gym:video:audit']"
          >驳回</el-button>
          <el-button
            link
            type="primary"
            icon="View"
            @click="handleView(scope.row)"
          >查看</el-button>
          <el-button
            link
            type="danger"
            icon="Delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['gym:video:remove']"
          >删除</el-button>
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

    <!-- Video Review Dialog -->
    <el-dialog v-model="open" :title="title" width="650px" append-to-body destroy-on-close>
      <div v-if="currentVideo" class="dialog-content">
        <div class="video-wrapper">
          <video width="100%" controls :src="currentVideo.videoUrl" :poster="currentVideo.coverUrl"></video>
        </div>
        
        <el-descriptions title="视频详细资料" :column="2" border size="small" class="mt20">
          <el-descriptions-item label="视频标题" :span="2">
            <strong>{{ currentVideo.title }}</strong>
          </el-descriptions-item>
          <el-descriptions-item label="作者">
            <el-tag size="small">{{ currentVideo.authorName }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="分类">
            <el-tag size="small" type="info">{{ currentVideo.category }}</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="观看次数">{{ currentVideo.views || 0 }} 次</el-descriptions-item>
          <el-descriptions-item label="上传时间">{{ parseTime(currentVideo.createTime) }}</el-descriptions-item>
          
          <el-descriptions-item label="审核状态" :span="currentVideo.status === 2 ? 1 : 2">
            <el-tag v-if="currentVideo.status === 0" type="warning" size="small">待审核</el-tag>
            <el-tag v-else-if="currentVideo.status === 1" type="success" size="small">已通过</el-tag>
            <el-tag v-else-if="currentVideo.status === 2" type="danger" size="small">已驳回</el-tag>
          </el-descriptions-item>
          <el-descriptions-item v-if="currentVideo.status === 2" label="驳回原因" :span="1">
            <span style="color: #F56C6C;">{{ currentVideo.rejectReason || '无' }}</span>
          </el-descriptions-item>

          <el-descriptions-item label="视频描述" :span="2">
            <div style="white-space: pre-wrap; word-break: break-all; color: #606266;">
              {{ currentVideo.description || '无描述' }}
            </div>
          </el-descriptions-item>
        </el-descriptions>
        
        <div v-if="currentVideo.status === 0" class="audit-actions mt20" style="text-align: center;">
          <el-button type="success" icon="Check" @click="handleAudit(currentVideo, 1); open = false" v-hasPermi="['gym:video:audit']">审核通过</el-button>
          <el-button type="danger" icon="Close" @click="handleAudit(currentVideo, 2); open = false" v-hasPermi="['gym:video:audit']">驳回申请</el-button>
        </div>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="open = false">关 闭</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- Upload Dialog -->
    <el-dialog v-model="uploadVisible" title="上传教学视频" width="600px" append-to-body destroy-on-close align-center>
      <el-form :model="uploadForm" :rules="uploadRules" ref="uploadFormRef" label-width="100px">
        <el-form-item label="视频标题" prop="title">
          <el-input v-model="uploadForm.title" placeholder="请输入标题"></el-input>
        </el-form-item>
        <el-form-item label="视频分类" prop="category">
          <el-select v-model="uploadForm.category" placeholder="请选择分类" style="width: 100%;">
            <el-option label="羽毛球" value="羽毛球" />
            <el-option label="篮球" value="篮球" />
            <el-option label="网球" value="网球" />
            <el-option label="足球" value="足球" />
            <el-option label="乒乓球" value="乒乓球" />
            <el-option label="游泳" value="游泳" />
          </el-select>
        </el-form-item>
        <el-form-item label="视频描述" prop="description">
          <el-input type="textarea" :rows="3" v-model="uploadForm.description" placeholder="请输入视频介绍"></el-input>
        </el-form-item>
        <el-form-item label="视频文件" prop="videoUrl">
          <el-upload
            class="video-uploader"
            drag
            action="#"
            :auto-upload="false"
            :show-file-list="true"
            :limit="1"
            :on-change="handleVideoChange"
            :on-remove="handleVideoRemove"
            accept="video/mp4,video/avi,video/quicktime"
          >
            <el-icon class="el-icon--upload"><upload /></el-icon>
            <div class="el-upload__text">将视频文件拖到此处，或<em>点击文件选取</em></div>
            <template #tip>
              <div class="el-upload__tip text-muted">请上传大小不超过50MB的视频文件 (mp4, avi, mov)</div>
            </template>
          </el-upload>
          <div v-if="generatedCover" class="generated-preview mt10">
            <p style="margin: 0 0 5px 0; color: #67c23a; font-size: 13px;">已自动截取封面与时长：{{ generatedDuration }}</p>
            <img :src="generatedCover" style="height: 80px; border-radius: 4px; border: 1px solid #dcdfe6;" />
          </div>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="uploadVisible = false">取 消</el-button>
          <el-button type="primary" :loading="uploading" @click="submitUpload">确 定</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="VideoAudit">
import { ref, reactive } from 'vue'
import { el } from 'element-plus/es/locale/index'
import { listVideo, auditVideo, delVideo, publishVideoAdmin } from "@/api/gym/video";
import { parseTime } from "@/utils/ruoyi";
import { ElMessage, ElMessageBox } from 'element-plus';
import request from '@/utils/request'
import { getToken } from '@/utils/auth'

const videoList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const total = ref(0);
const title = ref("查看视频");

const currentVideo = ref(null);

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    title: undefined,
    category: undefined,
    status: undefined
  }
});

const { queryParams } = data;

function getList() {
  loading.value = true;
  listVideo(queryParams).then(response => {
    videoList.value = response.rows;
    total.value = response.total;
    loading.value = false;
  });
}

function handleQuery() {
  queryParams.pageNum = 1;
  getList();
}

function resetQuery() {
  queryParams.title = undefined;
  queryParams.category = undefined;
  queryParams.status = undefined;
  handleQuery();
}

function handleView(row) {
  currentVideo.value = row;
  open.value = true;
}

function handleAudit(row, status) {
  if (status === 2) {
    ElMessageBox.prompt('请输入驳回原因', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      inputPattern: /\S+/,
      inputErrorMessage: '原因不能为空',
    }).then(({ value }) => {
      auditVideo({ videoId: row.videoId, status: 2, rejectReason: value }).then(() => {
        ElMessage.success("驳回成功");
        getList();
      });
    }).catch(() => {});
  } else {
    ElMessageBox.confirm('确认通过该视频审核吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }).then(() => {
      auditVideo({ videoId: row.videoId, status: 1 }).then(() => {
        ElMessage.success("审核通过");
        getList();
      });
    }).catch(() => {});
  }
}

function handleDelete(row) {
  ElMessageBox.confirm('是否确认删除该视频?', "警告", {
      confirmButtonText: "确定",
      cancelButtonText: "取消",
      type: "warning"
    }).then(function() {
      return delVideo(row.videoId);
    }).then(() => {
      getList();
      ElMessage.success("删除成功");
    }).catch(() => {});
}

// ==== Upload Logic ====
const uploadVisible = ref(false)
const uploading = ref(false)
const uploadFormRef = ref(null)
const uploadForm = ref({
  title: '',
  category: '',
  description: '',
  videoUrl: '',
  coverUrl: '',
  duration: ''
})

const uploadRules = {
  title: [{ required: true, message: '视频标题不能为空', trigger: 'blur' }],
  category: [{ required: true, message: '选择视频分类', trigger: 'change' }]
}

const handleUpload = () => {
  uploadForm.value = { title: '', category: '', description: '', videoUrl: '', coverUrl: '', duration: '' }
  rawVideoFile.value = null
  generatedCover.value = ''
  generatedDuration.value = ''
  uploadVisible.value = true
}

const rawVideoFile = ref(null)
const generatedCover = ref('')
const generatedDuration = ref('')

const handleVideoChange = (file) => {
  const isLt50M = file.size / 1024 / 1024 < 50;
  if (!isLt50M) {
    ElMessage.error('上传视频大小不能超过 50MB!');
    return;
  }
  rawVideoFile.value = file.raw;
  
  // Extract cover and duration locally
  const url = URL.createObjectURL(file.raw);
  const video = document.createElement('video');
  video.src = url;
  video.onloadedmetadata = () => {
    // Format duration
    const totalSeconds = Math.floor(video.duration);
    const m = Math.floor(totalSeconds / 60).toString().padStart(2, '0');
    const s = (totalSeconds % 60).toString().padStart(2, '0');
    generatedDuration.value = `${m}:${s}`;
    video.currentTime = 1 > video.duration ? 0 : 1; 
  };
  video.onseeked = () => {
    const canvas = document.createElement('canvas');
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    const ctx = canvas.getContext('2d');
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
    generatedCover.value = canvas.toDataURL('image/jpeg', 0.8);
    URL.revokeObjectURL(url);
  };
}

const handleVideoRemove = () => {
  rawVideoFile.value = null;
  generatedCover.value = '';
  generatedDuration.value = '';
}

const submitUpload = () => {
  uploadFormRef.value.validate(valid => {
    if (valid) {
      if (!rawVideoFile.value) {
        ElMessage.warning('请选择视频文件');
        return;
      }
      uploading.value = true;

      // Helper to upload File/Blob to Minio `/gym/video/uploadMedia`
      const uploadToMinio = (fileOrBlob, filename) => {
        const formData = new FormData();
        formData.append('file', fileOrBlob, filename);
        return request({
          url: '/gym/video/uploadMedia',
          method: 'post',
          data: formData,
          headers: { 'Content-Type': 'multipart/form-data', 'Authorization': 'Bearer ' + getToken(), repeatSubmit: false }
        }).then(res => res.url);
      };

      // Base64 to Blob
      let coverBlob = null;
      if (generatedCover.value) {
        const arr = generatedCover.value.split(',');
        const mime = arr[0].match(/:(.*?);/)[1];
        const bstr = atob(arr[1]);
        let n = bstr.length;
        const u8arr = new Uint8Array(n);
        while(n--){
            u8arr[n] = bstr.charCodeAt(n);
        }
        coverBlob = new Blob([u8arr], {type:mime});
      }

      const tasks = [uploadToMinio(rawVideoFile.value, rawVideoFile.value.name)];
      if (coverBlob) {
        tasks.push(uploadToMinio(coverBlob, 'cover.jpg'));
      }

      Promise.all(tasks).then(urls => {
        uploadForm.value.videoUrl = urls[0];
        uploadForm.value.coverUrl = urls[1] || '';
        uploadForm.value.duration = generatedDuration.value;
        
        return publishVideoAdmin(uploadForm.value);
      }).then(() => {
        ElMessage.success('视频上传成功，并且已直接发布');
        uploadVisible.value = false;
        handleVideoRemove();
        getList();
      }).catch(err => {
        ElMessage.error(err.message || '上传失败，请重试');
      }).finally(() => {
        uploading.value = false;
      });
    }
  })
}

getList();
</script>

<style scoped>
.app-container {
  padding: 20px;
}
.video-wrapper {
  background: #000;
  border-radius: 8px;
  overflow: hidden;
  max-height: 380px;
  display: flex;
  align-items: center;
  justify-content: center;
}
.video-wrapper video {
  max-height: 380px;
  outline: none;
}
.mt20 { margin-top: 20px; }
.mt10 { margin-top: 10px; }
.mb8 { margin-bottom: 8px; }
.text-muted { color: #909399; }
</style>
