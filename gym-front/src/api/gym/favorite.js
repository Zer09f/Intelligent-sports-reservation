import request from '@/utils/request'

// 查询我的收藏列表
export function listFavorite(query) {
    return request({
        url: '/gym/favorite/list',
        method: 'get',
        params: query
    })
}

// 检查是否收藏
export function checkFavorite(venueId) {
    return request({
        url: '/gym/favorite/check/' + venueId,
        method: 'get'
    })
}

// 新增收藏
export function addFavorite(data) {
    return request({
        url: '/gym/favorite',
        method: 'post',
        data: data
    })
}

// 取消收藏
export function cancelFavorite(venueId) {
    return request({
        url: '/gym/favorite/cancel/' + venueId,
        method: 'delete'
    })
}
