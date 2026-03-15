<template>
  <div class="login">
    <div class="login-container">
      <el-form ref="loginRef" :model="loginForm" :rules="loginRules" class="login-form animate-in">
        <div class="header-section">
          <div class="brand-logo">
            <svg-icon icon-class="peoples" class="logo-icon" />
          </div>
          <h3 class="title">{{ title }}</h3>
          <p class="subtitle">欢迎回来，开启您的健身之旅</p>
        </div>

        <el-form-item prop="username">
          <el-input
            v-model="loginForm.username"
            type="text"
            size="large"
            auto-complete="off"
            placeholder="账号 / 邮箱"
          >
            <template #prefix><svg-icon icon-class="user" class="input-icon" /></template>
          </el-input>
        </el-form-item>

        <el-form-item prop="password">
          <el-input
            v-model="loginForm.password"
            type="password"
            size="large"
            auto-complete="off"
            placeholder="密码"
            @keyup.enter="handleLogin"
            show-password
          >
            <template #prefix><svg-icon icon-class="password" class="input-icon" /></template>
          </el-input>
        </el-form-item>

        <el-form-item prop="code" v-if="captchaEnabled">
          <div class="captcha-wrapper">
            <el-input
              v-model="loginForm.code"
              size="large"
              auto-complete="off"
              placeholder="验证码"
              class="captcha-input"
              @keyup.enter="handleLogin"
            >
              <template #prefix><svg-icon icon-class="validCode" class="input-icon" /></template>
            </el-input>
            <div class="login-code" @click="getCode">
              <img :src="codeUrl" class="login-code-img" title="点击更换验证码"/>
            </div>
          </div>
        </el-form-item>

        <div class="form-actions">
          <el-checkbox v-model="loginForm.rememberMe">记住密码</el-checkbox>
          <div v-if="register" class="register-link">
            <router-link class="link-type" :to="'/register'">立即注册</router-link>
          </div>
        </div>

        <el-form-item style="width:100%;">
          <el-button
            :loading="loading"
            size="large"
            type="primary"
            class="login-submit"
            @click.prevent="handleLogin"
          >
            <span v-if="!loading">登 录</span>
            <span v-else>登 录 中...</span>
          </el-button>
        </el-form-item>
      </el-form>
    </div>

    <!--  底部  -->
    <div class="el-login-footer">
      <span>{{ footerContent }}</span>
    </div>
  </div>
</template>

<script setup>
import { getCodeImg } from "@/api/login"
import Cookies from "js-cookie"
import { encrypt, decrypt } from "@/utils/jsencrypt"
import useUserStore from '@/store/modules/user'
import defaultSettings from '@/settings'

const title = import.meta.env.VITE_APP_TITLE
const footerContent = defaultSettings.footerContent
const userStore = useUserStore()
const route = useRoute()
const router = useRouter()
const { proxy } = getCurrentInstance()

const loginForm = ref({
  username: "admin",
  password: "admin123",
  rememberMe: false,
  code: "",
  uuid: ""
})

const loginRules = {
  username: [{ required: true, trigger: "blur", message: "请输入您的账号" }],
  password: [{ required: true, trigger: "blur", message: "请输入您的密码" }],
  code: [{ required: true, trigger: "change", message: "请输入验证码" }]
}

const codeUrl = ref("")
const loading = ref(false)
// 验证码开关
const captchaEnabled = ref(true)
// 注册开关
const register = ref(true)
const redirect = ref(undefined)

watch(route, (newRoute) => {
    redirect.value = newRoute.query && newRoute.query.redirect
}, { immediate: true })

function handleLogin() {
  proxy.$refs.loginRef.validate(valid => {
    if (valid) {
      loading.value = true
      // 勾选了需要记住密码设置在 cookie 中设置记住用户名和密码
      if (loginForm.value.rememberMe) {
        Cookies.set("username", loginForm.value.username, { expires: 30 })
        Cookies.set("password", encrypt(loginForm.value.password), { expires: 30 })
        Cookies.set("rememberMe", loginForm.value.rememberMe, { expires: 30 })
      } else {
        // 否则移除
        Cookies.remove("username")
        Cookies.remove("password")
        Cookies.remove("rememberMe")
      }
        // 调用action的登录方法
      userStore.login(loginForm.value).then(() => {
        const query = route.query
        const otherQueryParams = Object.keys(query).reduce((acc, cur) => {
          if (cur !== "redirect") {
            acc[cur] = query[cur]
          }
          return acc
        }, {})
        // 用户端登录后应该直接进入到首页，而不是之前的页面
        if (redirect.value && redirect.value.startsWith('/user')) {
          router.push({ path: "/user/", query: otherQueryParams })
        } else {
          router.push({ path: redirect.value || "/", query: otherQueryParams })
        }
      }).catch(() => {
        loading.value = false
        // 重新获取验证码
        if (captchaEnabled.value) {
          getCode()
        }
      })
    }
  })
}

function getCode() {
  getCodeImg().then(res => {
    captchaEnabled.value = res.captchaEnabled === undefined ? true : res.captchaEnabled
    console.log("验证码响应数据:", res)
    if (captchaEnabled.value) {
      codeUrl.value = "data:image/png;base64," + res.img.replace(/[\r\n\s]/g, "")
      loginForm.value.uuid = res.uuid
    }
  })
}

function getCookie() {
  const username = Cookies.get("username")
  const password = Cookies.get("password")
  const rememberMe = Cookies.get("rememberMe")
  loginForm.value = {
    username: username === undefined ? loginForm.value.username : username,
    password: password === undefined ? loginForm.value.password : decrypt(password),
    rememberMe: rememberMe === undefined ? false : Boolean(rememberMe)
  }
}

getCode()
getCookie()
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

.login {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100vh;
  width: 100vw;
  background-image: linear-gradient(rgba(0, 0, 0, 0.4), rgba(0, 0, 0, 0.4)), url("../assets/images/login-background-premium.png");
  background-size: cover;
  background-position: center;
  overflow: hidden;
}

.login-container {
  display: flex;
  justify-content: center;
  align-items: center;
  width: 100%;
  padding: 20px;
}

.login-form {
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(15px);
  box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.37);
  border: 1px solid rgba(255, 255, 255, 0.18);
  width: 440px;
  padding: 40px 40px 30px 40px;
  z-index: 10;
  color: #fff;

  &.animate-in {
    animation: slideUpFade 0.8s ease-out forwards;
  }

  .header-section {
    text-align: center;
    margin-bottom: 40px;

    .brand-logo {
      width: 64px;
      height: 64px;
      background: rgba(255, 255, 255, 0.2);
      border-radius: 16px;
      margin: 0 auto 20px;
      display: flex;
      justify-content: center;
      align-items: center;
      
      .logo-icon {
        width: 32px;
        height: 32px;
        color: #fff;
      }
    }

    .title {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
      color: #fff;
      letter-spacing: 1px;
    }

    .subtitle {
      margin-top: 8px;
      font-size: 14px;
      color: rgba(255, 255, 255, 0.7);
    }
  }

  :deep(.el-form-item) {
    margin-bottom: 24px;
    
    .el-form-item__error {
      color: #ff9e9e;
      padding-top: 4px;
    }
  }

  :deep(.el-input) {
    .el-input__wrapper {
      background: rgba(255, 255, 255, 0.1) !important;
      box-shadow: none !important;
      border: 1px solid rgba(255, 255, 255, 0.2);
      border-radius: 12px;
      padding: 0 16px;
      height: 48px;
      transition: all 0.3s;

      &:hover, &.is-focus {
        border-color: rgba(255, 255, 255, 0.5);
        background: rgba(255, 255, 255, 0.15) !important;
      }
      
      .el-input__inner {
        color: #fff !important;
        font-size: 15px;
        
        &::placeholder {
          color: rgba(255, 255, 255, 0.5);
        }
      }
    }
    
    .input-icon {
      color: rgba(255, 255, 255, 0.6);
      font-size: 18px;
    }
  }

  .captcha-wrapper {
    display: flex;
    gap: 12px;
    width: 100%;

    .captcha-input {
      flex: 1;
    }

    .login-code {
      width: 120px;
      height: 48px;
      background: rgba(255, 255, 255, 0.2);
      border-radius: 12px;
      overflow: hidden;
      cursor: pointer;
      border: 1px solid rgba(255, 255, 255, 0.1);
      
      .login-code-img {
        width: 100%;
        height: 100%;
        object-fit: cover;
      }
    }
  }

  .form-actions {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 24px;
    
    :deep(.el-checkbox) {
      color: rgba(255, 255, 255, 0.8);
      .el-checkbox__inner {
        background-color: rgba(255, 255, 255, 0.1);
        border-color: rgba(255, 255, 255, 0.3);
      }
      &.is-checked .el-checkbox__inner {
        background-color: #409eff;
        border-color: #409eff;
      }
    }

    .link-type {
      color: #409eff;
      text-decoration: none;
      font-size: 14px;
      font-weight: 500;
      transition: color 0.3s;
      
      &:hover {
        color: #79bbff;
      }
    }
  }

  .login-submit {
    height: 50px;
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
      background: linear-gradient(135deg, #66b1ff 0%, #409eff 100%);
    }
    
    &:active {
      transform: translateY(0);
    }
  }
}

.el-login-footer {
  position: fixed;
  bottom: 20px;
  width: 100%;
  text-align: center;
  color: rgba(255, 255, 255, 0.6);
  font-size: 12px;
  letter-spacing: 0.5px;
}
</style>
