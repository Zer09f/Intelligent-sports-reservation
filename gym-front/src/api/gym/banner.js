import request from '@/utils/request'

// 查询轮播图列表
export function listBanner(query) {
    return request({
        url: '/gym/banner/page',
        method: 'get',
        params: query
    })
}

// 查询全部启用轮播图（用户端/首页公开）
export function getActiveBanners() {
    return request({
        url: '/gym/banner/list',
        method: 'get'
    })
}

// 查询轮播图详细
export function getBanner(bannerId) {
    return request({
        url: '/gym/banner/' + bannerId,
        method: 'get'
    })
}

// 新增轮播图
export function addBanner(data) {
    return request({
        url: '/gym/banner',
        method: 'post',
        data: data
    })
}

// 修改轮播图
export function updateBanner(data) {
    return request({
        url: '/gym/banner',
        method: 'put',
        data: data
    })
}

// 删除轮播图
export function delBanner(bannerId) {
    return request({
        url: '/gym/banner/' + bannerId,
        method: 'delete'
    })
}
