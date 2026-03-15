import request from '@/utils/request'

// 公告列表
export function listAnnouncement(query) {
    return request({ url: '/gym/announcement/list', method: 'get', params: query })
}

// 新增公告
export function addAnnouncement(data) {
    return request({ url: '/gym/announcement', method: 'post', data })
}

// 修改公告
export function updateAnnouncement(data) {
    return request({ url: '/gym/announcement', method: 'put', data })
}

// 公告详情
export function getAnnouncement(id) {
    return request({ url: '/gym/announcement/' + id, method: 'get' })
}

// 删除公告
export function delAnnouncement(id) {
    return request({ url: '/gym/announcement/' + id, method: 'delete' })
}
