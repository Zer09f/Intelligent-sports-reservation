import request from '@/utils/request'

// 查询已发布的视频列表（用户端）
export function listPublishVideo(query) {
    return request({
        url: '/gym/video/publishList',
        method: 'get',
        params: query
    })
}

// 查询我的视频列表（用户端）
export function listMyVideo(query) {
    return request({
        url: '/gym/video/myList',
        method: 'get',
        params: query
    })
}

// 查询所有视频列表（管理端）
export function listVideo(query) {
    return request({
        url: '/gym/video/list',
        method: 'get',
        params: query
    })
}

// 获取视频详细信息
export function getVideo(videoId) {
    return request({
        url: '/gym/video/' + videoId,
        method: 'get'
    })
}

// 增加观看次数
export function viewVideo(videoId) {
    return request({
        url: '/gym/video/view/' + videoId,
        method: 'get'
    })
}

// 用户端上传视频
export function uploadVideo(data) {
    return request({
        url: '/gym/video/upload',
        method: 'post',
        data: data
    })
}

// 管理端审核视频
export function auditVideo(data) {
    return request({
        url: '/gym/video/audit',
        method: 'put',
        data: data
    })
}

// 管理端直接发布/上传视频
export function publishVideoAdmin(data) {
    return request({
        url: '/gym/video/adminUpload',
        method: 'post',
        data: data
    })
}

// 删除视频
export function delVideo(videoId) {
    return request({
        url: '/gym/video/' + videoId,
        method: 'delete'
    })
}
