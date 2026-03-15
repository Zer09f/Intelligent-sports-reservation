<template>
  <div class="register">
    <div class="register-container">
      <el-form ref="registerRef" :model="registerForm" :rules="registerRules" class="register-form animate-in">
        <div class="header-section">
          <div class="brand-logo">
            <svg-icon icon-class="peoples" class="logo-icon" />
          </div>
          <h3 class="title">加入 {{ title }}</h3>
          <p class="subtitle">创建您的账号，开启健康生活</p>
        </div>

        <el-form-item prop="username">
          <el-input 
            v-model="registerForm.username" 
            type="text" 
            size="large" 
            auto-complete="off" 
            placeholder="账号（2-20位字符）"
          >
            <template #prefix><svg-icon icon-class="user" class="input-icon" /></template>
          </el-input>
        </el-form-item>

        <el-form-item prop="email">
          <div class="email-input-wrapper">
            <el-input
              v-model="registerForm.email"
              type="text"
              size="large"
              auto-complete="off"
              placeholder="电子邮箱"
              class="email-input"
            >
              <template #prefix><svg-icon icon-class="email" class="input-icon" /></template>
            </el-input>
            <el-button
              size="large"
              type="primary"
              :disabled="emailCodeDisabled"
              @click="handleSendEmailCode"
              class="send-code-btn"
            >
              {{ emailCodeButtonText }}
            </el-button>
          </div>
        </el-form-item>

        <el-form-item prop="password">
          <el-input
            v-model="registerForm.password"
            type="password"
            size="large"
            auto-complete="off"
            placeholder="登录密码"
            @keyup.enter="handleRegister"
            @input="handlePasswordInput"
            show-password
          >
            <template #prefix><svg-icon icon-class="password" class="input-icon" /></template>
          </el-input>
          <!-- 密码强度显示 -->
          <div v-if="registerForm.password" class="password-strength">
            <div class="strength-bar-wrapper">
              <div 
                class="strength-bar" 
                :style="{ 
                  width: passwordStrength.percentage + '%', 
                  backgroundColor: passwordStrength.color 
                }"
              ></div>
            </div>
            <div class="strength-info">
              <span class="strength-label">密码强度</span>
              <span class="strength-text" :style="{ color: passwordStrength.color }">
                {{ passwordStrength.text }}
              </span>
            </div>
          </div>
        </el-form-item>

        <el-form-item prop="confirmPassword">
          <el-input
            v-model="registerForm.confirmPassword"
            type="password"
            size="large"
            auto-complete="off"
            placeholder="确认登录密码"
            @keyup.enter="handleRegister"
            show-password
          >
            <template #prefix><svg-icon icon-class="password" class="input-icon" /></template>
          </el-input>
        </el-form-item>

        <el-form-item prop="emailCode">
          <el-input
            size="large"
            v-model="registerForm.emailCode"
            auto-complete="off"
            placeholder="6位邮箱验证码"
            @keyup.enter="handleRegister"
          >
            <template #prefix><svg-icon icon-class="validCode" class="input-icon" /></template>
          </el-input>
        </el-form-item>

        <div class="form-extra">
          <el-form-item prop="agreeToTerms">
            <el-checkbox v-model="registerForm.agreeToTerms">
              我已阅读并同意
              <router-link to="/terms" target="_blank" class="terms-link">《用户协议》</router-link>
            </el-checkbox>
          </el-form-item>
        </div>

        <el-form-item style="width:100%;">
          <el-button
            :loading="loading"
            size="large" 
            type="primary"
            class="register-submit"
            @click.prevent="handleRegister"
          >
            <span v-if="!loading">注 册</span>
            <span v-else>注 册 中...</span>
          </el-button>
          <div class="login-link">
            <router-link class="link-type" :to="'/login'">已有账户？去登录</router-link>
          </div>
        </el-form-item>
      </el-form>
    </div>
    <!--  底部  -->
    <div class="el-register-footer">
      <span>{{ footerContent }}</span>
    </div>
  </div>
</template>

<script setup>
import { ElMessageBox, ElMessage } from "element-plus"
import { register, sendEmailCode as sendEmailCodeApi } from "@/api/login"
import { checkPasswordStrength, meetsMinimumRequirement } from "@/utils/passwordStrength"
import defaultSettings from '@/settings'

const title = import.meta.env.VITE_APP_TITLE
const footerContent = defaultSettings.footerContent
const router = useRouter()
const { proxy } = getCurrentInstance()

const registerForm = ref({
  username: "",
  email: "",
  password: "",
  confirmPassword: "",
  emailCode: "",
  agreeToTerms: false
})

// 密码强度
const passwordStrength = ref({ level: 'weak', text: '弱', color: '#f56c6c', percentage: 0 })

// 密码输入处理
function handlePasswordInput() {
  passwordStrength.value = checkPasswordStrength(registerForm.value.password)
}

// 密码强度验证器
const validatePasswordStrength = (rule, value, callback) => {
  if (!value) {
    callback(new Error("请输入您的密码"))
  } else if (!meetsMinimumRequirement(value)) {
    callback(new Error("密码强度不足"))
  } else {
    callback()
  }
}

const equalToPassword = (rule, value, callback) => {
  if (registerForm.value.password !== value) {
    callback(new Error("两次输入的密码不一致"))
  } else {
    callback()
  }
}

// 用户协议验证器
const validateAgreeToTerms = (rule, value, callback) => {
  if (!value) {
    callback(new Error("请先同意用户协议"))
  } else {
    callback()
  }
}

const registerRules = {
  username: [
    { required: true, trigger: "blur", message: "请输入您的账号" },
    { min: 2, max: 20, message: "长度应在 2-20 之间", trigger: "blur" }
  ],
  email: [
    { required: true, trigger: "blur", message: "请输入您的邮箱" },
    { type: "email", message: "邮箱格式不正确", trigger: "blur" }
  ],
  password: [
    { required: true, trigger: "blur", message: "请输入您的密码" },
    { min: 5, max: 20, message: "长度应在 5-20 之间", trigger: "blur" },
    { pattern: /^[^<>"'|\\]+$/, message: "包含非法字符", trigger: "blur" },
    { validator: validatePasswordStrength, trigger: "blur" }
  ],
  confirmPassword: [
    { required: true, trigger: "blur", message: "请再次输入密码" },
    { required: true, validator: equalToPassword, trigger: "blur" }
  ],
  emailCode: [
    { required: true, trigger: "blur", message: "请输入验证码" },
    { len: 6, message: "验证码应为6位", trigger: "blur" }
  ],
  agreeToTerms: [
    { required: true, validator: validateAgreeToTerms, trigger: "change" }
  ]
}

const loading = ref(false)
const emailCodeDisabled = ref(false)
const emailCodeButtonText = ref("发送验证码")
let emailCodeTimer = null

function handleRegister() {
  proxy.$refs.registerRef.validate(valid => {
    if (valid) {
      loading.value = true
      register(registerForm.value).then(res => {
        const username = registerForm.value.username
        ElMessageBox.alert("<font color='red'>恭喜你，您的账号 " + username + " 注册成功！</font>", "系统提示", {
          dangerouslyUseHTMLString: true,
          type: "success",
        }).then(() => {
          router.push("/login")
        }).catch(() => {})
      }).catch(() => {
        loading.value = false
      })
    }
  })
}

onUnmounted(() => {
  if (emailCodeTimer) {
    clearInterval(emailCodeTimer)
  }
})

function handleSendEmailCode() {
  // 验证邮箱格式
  if (!registerForm.value.email) {
    ElMessage.warning("请先输入邮箱地址")
    return
  }
  
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
  if (!emailRegex.test(registerForm.value.email)) {
    ElMessage.warning("请输入正确的邮箱格式")
    return
  }

  emailCodeDisabled.value = true
  let countdown = 60
  emailCodeButtonText.value = countdown + "s后重发"
  
  sendEmailCodeApi(registerForm.value.email).then(() => {
    ElMessage.success("验证码已发送，请注意查收")
    
    emailCodeTimer = setInterval(() => {
      countdown--
      if (countdown <= 0) {
        clearInterval(emailCodeTimer)
        emailCodeDisabled.value = false
        emailCodeButtonText.value = "发送验证码"
      } else {
        emailCodeButtonText.value = countdown + "s后重发"
      }
    }, 1000)
  }).catch((error) => {
    emailCodeDisabled.value = false
    emailCodeButtonText.value = "发送验证码"
    const msg = error?.response?.data?.msg
      || error?.message
      || "此邮箱已被注册"
    ElMessage.error(msg)
  })
}
</script>

<style lang='scss' scoped>
@keyframes slideUpFade {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.register {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  width: 100vw;
  background-image: linear-gradient(rgba(0, 0, 0, 0.4), rgba(0, 0, 0, 0.4)), url("../assets/images/login-background-premium.png");
  background-size: cover;
  background-position: center;
  overflow-y: auto;
  padding: 40px 0;
}

.register-container {
  display: flex;
  justify-content: center;
  align-items: center;
  width: 100%;
  padding: 20px;
}

.register-form {
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(15px);
  box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
  border: 1px solid rgba(255, 255, 255, 0.18);
  width: 480px;
  padding: 40px;
  z-index: 10;
  color: #fff;

  &.animate-in {
    animation: slideUpFade 0.8s ease-out forwards;
  }

  .header-section {
    text-align: center;
    margin-bottom: 30px;

    .brand-logo {
      width: 56px;
      height: 56px;
      background: rgba(255, 255, 255, 0.2);
      border-radius: 14px;
      margin: 0 auto 16px;
      display: flex;
      justify-content: center;
      align-items: center;
      
      .logo-icon {
        width: 28px;
        height: 28px;
        color: #fff;
      }
    }

    .title {
      margin: 0;
      font-size: 24px;
      font-weight: 700;
      color: #fff;
    }

    .subtitle {
      margin-top: 8px;
      font-size: 14px;
      color: rgba(255, 255, 255, 0.7);
    }
  }

  :deep(.el-form-item) {
    margin-bottom: 20px;
    
    .el-form-item__error {
      color: #ff9e9e;
    }
  }

  :deep(.el-input) {
    .el-input__wrapper {
      background: rgba(255, 255, 255, 0.1) !important;
      box-shadow: none !important;
      border: 1px solid rgba(255, 255, 255, 0.2);
      border-radius: 12px;
      padding: 0 16px;
      height: 44px;
      transition: all 0.3s;

      &:hover, &.is-focus {
        border-color: rgba(255, 255, 255, 0.5);
        background: rgba(255, 255, 255, 0.15) !important;
      }
      
      .el-input__inner {
        color: #fff !important;
        font-size: 14px;
        
        &::placeholder {
          color: rgba(255, 255, 255, 0.5);
        }
      }
    }
    
    .input-icon {
      color: rgba(255, 255, 255, 0.6);
    }
  }

  .email-input-wrapper {
    display: flex;
    gap: 12px;
    width: 100%;

    .email-input {
      flex: 1;
    }

    .send-code-btn {
      width: 130px;
      height: 44px;
      border-radius: 12px;
      background: rgba(255, 255, 255, 0.2);
      border: 1px solid rgba(255, 255, 255, 0.2);
      color: #fff;
      font-weight: 500;
      
      &:hover:not(:disabled) {
        background: rgba(255, 255, 255, 0.3);
        border-color: rgba(255, 255, 255, 0.4);
      }
      
      &:disabled {
        background: rgba(255, 255, 255, 0.05);
        color: rgba(255, 255, 255, 0.4);
      }
    }
  }

  .password-strength {
    margin-top: 8px;
    padding: 0 4px;
    
    .strength-bar-wrapper {
      width: 100%;
      height: 4px;
      background-color: rgba(255, 255, 255, 0.1);
      border-radius: 2px;
      overflow: hidden;
      margin-bottom: 6px;
      
      .strength-bar {
        height: 100%;
        transition: all 0.4s ease;
      }
    }
    
    .strength-info {
      display: flex;
      justify-content: space-between;
      font-size: 12px;
      
      .strength-label {
        color: rgba(255, 255, 255, 0.5);
      }
      
      .strength-text {
        font-weight: 600;
      }
    }
  }

  .form-extra {
    margin: 10px 0 20px;
    
    :deep(.el-checkbox) {
      color: rgba(255, 255, 255, 0.8);
      .el-checkbox__label {
        font-size: 13px;
      }
      .el-checkbox__inner {
        background-color: rgba(255, 255, 255, 0.1);
        border-color: rgba(255, 255, 255, 0.3);
      }
    }
    
    .terms-link {
      color: #409eff;
      text-decoration: none;
      &:hover {
        text-decoration: underline;
      }
    }
  }

  .register-submit {
    height: 48px;
    border-radius: 12px;
    font-size: 16px;
    font-weight: 600;
    letter-spacing: 2px;
    background: linear-gradient(135deg, #409eff 0%, #3a8ee6 100%);
    border: none;
    box-shadow: 0 4px 15px rgba(64, 158, 255, 0.3);
    transition: all 0.3s;
    width: 100%;

    &:hover {
      transform: translateY(-2px);
      box-shadow: 0 6px 20px rgba(64, 158, 255, 0.4);
    }
  }

  .login-link {
    text-align: center;
    margin-top: 20px;
    
    .link-type {
      color: rgba(255, 255, 255, 0.6);
      text-decoration: none;
      font-size: 14px;
      transition: color 0.3s;
      
      &:hover {
        color: #409eff;
      }
    }
  }
}

.el-register-footer {
  position: fixed;
  bottom: 20px;
  width: 100%;
  text-align: center;
  color: rgba(255, 255, 255, 0.5);
  font-size: 12px;
}
</style>
