import request from '@/utils/request'

// 场地列表
export function listCourt(query) {
    return request({ url: '/gym/court/list', method: 'get', params: query })
}

// 新增场地
export function addCourt(data) {
    return request({ url: '/gym/court', method: 'post', data })
}

// 修改场地
export function updateCourt(data) {
    return request({ url: '/gym/court', method: 'put', data })
}

// 删除场地
export function delCourt(courtId) {
    return request({ url: '/gym/court/' + courtId, method: 'delete' })
}
