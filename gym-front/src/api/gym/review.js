import request from '@/utils/request'

// 查询评价列表
export function listReview(query) {
    return request({
        url: '/gym/review/list',
        method: 'get',
        params: query
    })
}

// 用户查询自己的评价列表
export function listMyReview(query) {
    return request({
        url: '/gym/booking/myReviews',
        method: 'get',
        params: query
    })
}

// 查询评价详细
export function getReview(reviewId) {
    return request({
        url: '/gym/review/' + reviewId,
        method: 'get'
    })
}

// 回复评价
export function replyReview(data) {
    return request({
        url: '/gym/review/reply',
        method: 'put',
        data: data
    })
}

// 修改评价状态
export function changeReviewStatus(reviewId, status) {
    const data = {
        reviewId,
        status
    }
    return request({
        url: '/gym/review/changeStatus',
        method: 'put',
        data: data
    })
}

// 删除评价
export function delReview(reviewId) {
    return request({
        url: '/gym/review/' + reviewId,
        method: 'delete'
    })
}
