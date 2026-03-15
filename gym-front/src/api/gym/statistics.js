import request from '@/utils/request'

// 仪表盘汇总数据（含每日明细）
export function getDashboardStats() {
    return request({ url: '/gym/statistics/summary', method: 'get' })
}

// 每日统计列表
export function listDailyStats(query) {
    return request({ url: '/gym/statistics/daily', method: 'get', params: query })
}
