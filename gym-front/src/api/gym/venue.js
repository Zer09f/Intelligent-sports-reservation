import request from '@/utils/request'

// 场地列表
export function listVenue(query) {
    return request({ url: '/gym/venue/list', method: 'get', params: query })
}

// 场地详情
export function getVenue(venueId) {
    return request({ url: '/gym/venue/' + venueId, method: 'get' })
}

// 新增场地
export function addVenue(data) {
    return request({ url: '/gym/venue', method: 'post', data })
}

// 修改场地
export function updateVenue(data) {
    return request({ url: '/gym/venue', method: 'put', data })
}

// 删除场地
export function delVenue(venueId) {
    return request({ url: '/gym/venue/' + venueId, method: 'delete' })
}
