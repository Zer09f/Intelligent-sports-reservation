<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="68px">
      <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" label-width="68px">
        <el-form-item label="场馆" prop="venueId">
          <el-select v-model="queryParams.venueId" placeholder="请选择场馆" clearable @change="handleVenueChange">
            <el-option
              v-for="item in venueOptions"
              :key="item.venueId"
              :label="item.name"
              :value="item.venueId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="场地" prop="courtId">
          <el-select v-model="queryParams.courtId" placeholder="请选择场地" clearable>
            <el-option
              v-for="item in courtOptions"
              :key="item.courtId"
              :label="item.name"
              :value="item.courtId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="日期" prop="slotDate">
          <el-date-picker clearable
            v-model="queryParams.slotDate"
            type="date"
            value-format="yyyy-MM-dd"
            placeholder="请选择日期">
          </el-date-picker>
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-select v-model="queryParams.status" placeholder="时段状态" clearable>
            <el-option label="空闲" :value="0" />
            <el-option label="锁定" :value="1" />
            <el-option label="已预约" :value="2" />
            <el-option label="已关闭" :value="3" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
          <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
        </el-form-item>
      </el-form>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="el-icon-delete"
          size="mini"
          :disabled="multiple"
          @click="handleDelete"
          v-hasPermi="['gym:timeslot:remove']"
        >删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="timeslotList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="场馆" align="center" prop="venueName" />
      <el-table-column label="场地" align="center" prop="courtName" />
      <el-table-column label="日期" align="center" prop="slotDate" width="120">
        <template slot-scope="scope">
          <span>{{ parseTime(scope.row.slotDate, '{y}-{m}-{d}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="开始时间" align="center" prop="startTime" />
      <el-table-column label="结束时间" align="center" prop="endTime" />
      <el-table-column label="价格" align="center" prop="price" />
      <el-table-column label="状态" align="center" prop="status">
        <template slot-scope="scope">
          <el-tag v-if="scope.row.status === 0" type="success">空闲</el-tag>
          <el-tag v-else-if="scope.row.status === 1" type="warning">锁定</el-tag>
          <el-tag v-else-if="scope.row.status === 2" type="info">已预约</el-tag>
          <el-tag v-else-if="scope.row.status === 3" type="danger">已关闭</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button
            size="mini"
            type="text"
            icon="el-icon-edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['gym:timeslot:edit']"
          >修改</el-button>
          <el-button
            size="mini"
            type="text"
            icon="el-icon-delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['gym:timeslot:remove']"
          >删除</el-button>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination
      v-show="total>0"
      :total="total"
      :page.sync="queryParams.pageNum"
      :limit.sync="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 添加或修改场馆时段库存对话框 -->
    <el-dialog :title="title" :visible.sync="open" width="500px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="价格" prop="price">
          <el-input-number v-model="form.price" :precision="2" :step="1" :min="0"></el-input-number>
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio :label="0">空闲</el-radio>
            <el-radio :label="1">锁定</el-radio>
            <el-radio :label="2">已预约</el-radio>
            <el-radio :label="3">已关闭</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import { listTimeslot, getTimeslot, delTimeslot, updateTimeslot } from "@/api/gym/timeslot";
import { listVenue } from "@/api/gym/venue";
import { listCourt } from "@/api/gym/court";

export default {
  name: "Timeslot",
  data() {
    return {
      // 遮罩层
      loading: true,
      // 选中数组
      ids: [],
      // 非单个禁用
      single: true,
      // 非多个禁用
      multiple: true,
      // 显示搜索条件
      showSearch: true,
      // 总条数
      total: 0,
      // 场馆时段库存表格数据
      timeslotList: [],
      // 弹出层标题
      title: "",
      // 是否显示弹出层
      open: false,
      // 场馆选项
      venueOptions: [],
      // 场地选项
      courtOptions: [],
      // 查询参数
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        venueId: null,
        courtId: null,
        slotDate: null,
        status: null
      },
      // 表单参数
      form: {},
      // 表单校验
      rules: {
        price: [
          { required: true, message: "价格不能为空", trigger: "blur" }
        ],
        status: [
          { required: true, message: "状态不能为空", trigger: "blur" }
        ]
      }
    };
  },
  created() {
    this.getVenueList();
    this.getList();
  },
  methods: {
    /** 查询场馆列表 */
    getVenueList() {
      listVenue().then(response => {
        this.venueOptions = response.rows;
      });
    },
    /** 场馆选择变更 */
    handleVenueChange(venueId) {
      this.queryParams.courtId = null;
      if (venueId) {
        listCourt({ venueId: venueId }).then(response => {
          this.courtOptions = response.rows;
        });
      } else {
        this.courtOptions = [];
      }
    },
    /** 查询场馆时段库存列表 */
    getList() {
      this.loading = true;
      listTimeslot(this.queryParams).then(response => {
        this.timeslotList = response.rows;
        this.total = response.total;
        this.loading = false;
      });
    },
    // 取消按钮
    cancel() {
      this.open = false;
      this.reset();
    },
    // 表单重置
    reset() {
      this.form = {
        slotId: null,
        price: null,
        status: 0
      };
      this.resetForm("form");
    },
    /** 搜索按钮操作 */
    handleQuery() {
      this.queryParams.pageNum = 1;
      this.getList();
    },
    /** 重置按钮操作 */
    resetQuery() {
      this.queryParams.venueId = null;
      this.queryParams.courtId = null;
      this.courtOptions = [];
      this.resetForm("queryForm");
      this.handleQuery();
    },
    // 多选框选中数据
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.slotId)
      this.single = selection.length!==1
      this.multiple = !selection.length
    },
    /** 修改按钮操作 */
    handleUpdate(row) {
      this.reset();
      const slotId = row.slotId || this.ids
      getTimeslot(slotId).then(response => {
        this.form = response.data;
        this.open = true;
        this.title = "修改场馆时段";
      });
    },
    /** 提交按钮 */
    submitForm() {
      this.$refs["form"].validate(valid => {
        if (valid) {
          if (this.form.slotId != null) {
            updateTimeslot(this.form).then(response => {
              this.$modal.msgSuccess("修改成功");
              this.open = false;
              this.getList();
            });
          }
        }
      });
    },
    /** 删除按钮操作 */
    handleDelete(row) {
      const slotIds = row.slotId || this.ids;
      this.$modal.confirm('是否确认删除时段编号为"' + slotIds + '"的数据项？').then(function() {
        return delTimeslot(slotIds);
      }).then(() => {
        this.getList();
        this.$modal.msgSuccess("删除成功");
      }).catch(() => {});
    }
  }
};
</script>
