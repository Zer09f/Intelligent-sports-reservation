import router from './router'
import { ElMessage } from 'element-plus'
import NProgress from 'nprogress'
import 'nprogress/nprogress.css'
import { getToken } from '@/utils/auth'
import { isHttp, isPathMatch } from '@/utils/validate'
import { isRelogin } from '@/utils/request'
import useUserStore from '@/store/modules/user'
import useSettingsStore from '@/store/modules/settings'
import usePermissionStore from '@/store/modules/permission'

NProgress.configure({ showSpinner: false })

const whiteList = ['/login', '/register', '/user', '/user/', '/user/**']

const isWhiteList = (path) => {
  return whiteList.some(pattern => isPathMatch(pattern, path))
}

router.beforeEach((to, from, next) => {
  NProgress.start()
  if (getToken()) {
    to.meta.title && useSettingsStore().setTitle(to.meta.title)
    /* has token*/
    if (to.path === '/login') {
      // 已登录用户访问登录页 → 根据角色跳转
      const roles = useUserStore().roles
      if (roles.includes('user') && !roles.includes('admin')) {
        next({ path: '/user/' })
      } else {
        next({ path: '/' })
      }
      NProgress.done()
    } else if (isWhiteList(to.path)) {
      // 白名单页面直接放行，但如果有 token 且用户信息未加载，则后台静默加载
      if (useUserStore().roles.length === 0) {
        useUserStore().getInfo().catch(() => { })
      }
      next()
    } else {
      if (useUserStore().roles.length === 0) {
        isRelogin.show = true
        // 判断当前用户是否已拉取完user_info信息
        useUserStore().getInfo().then(() => {
          isRelogin.show = false
          usePermissionStore().generateRoutes().then(accessRoutes => {
            // 根据roles权限生成可访问的路由表
            accessRoutes.forEach(route => {
              if (!isHttp(route.path)) {
                router.addRoute(route) // 动态添加可访问路由表
              }
            })
            // 普通用户访问管理端页面 → 重定向到用户端
            const roles = useUserStore().roles
            if (roles.includes('user') && !roles.includes('admin') && !to.path.startsWith('/user')) {
              next({ path: '/user/', replace: true })
            } else {
              next({ ...to, replace: true }) // hack方法 确保addRoutes已完成
            }
          })
        }).catch(err => {
          useUserStore().logOut().then(() => {
            ElMessage.error(err)
            next({ path: '/' })
          })
        })
      } else {
        // 已有角色信息，普通用户不准进管理端
        const roles = useUserStore().roles
        if (roles.includes('user') && !roles.includes('admin') && !to.path.startsWith('/user')) {
          next({ path: '/user/', replace: true })
          NProgress.done()
        } else {
          next()
        }
      }
    }
  } else {
    // 没有token
    if (isWhiteList(to.path)) {
      // 在免登录白名单，直接进入
      next()
    } else {
      next(`/login?redirect=${to.fullPath}`) // 否则全部重定向到登录页
      NProgress.done()
    }
  }
})

router.afterEach(() => {
  NProgress.done()
})
