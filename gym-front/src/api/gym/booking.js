import request from '@/utils/request'

// 管理端 - 预约列表
export function listBooking(query) {
    return request({ url: '/gym/booking/list', method: 'get', params: query })
}

// 预约详情
export function getBooking(bookingId) {
    return request({ url: '/gym/booking/' + bookingId, method: 'get' })
}

// 管理端 - 核销码验证
export function verifyBooking(code) {
    return request({ url: '/gym/booking/verify/' + code, method: 'get' })
}

// 管理端 - 确认核销
export function checkInBooking(bookingId) {
    return request({ url: '/gym/booking/checkIn/' + bookingId, method: 'put' })
}

// 取消订单
export function cancelBooking(bookingId, data) {
    return request({ url: '/gym/booking/cancel/' + bookingId, method: 'put', data })
}

// 用户端 - 创建预约
export function createBooking(data) {
    return request({ url: '/gym/booking', method: 'post', data })
}

// 用户端 - 我的预约列表
export function myBookings(query) {
    return request({ url: '/gym/booking/my', method: 'get', params: query })
}

// 用户端 - 模拟支付
export function payBooking(bookingId, payType) {
    return request({ url: '/gym/booking/pay/' + bookingId, method: 'put', params: { payType } })
}

// 用户端 - 查询已预约时段
export function getBookedSlots(courtId, bookingDate) {
    return request({ url: '/gym/booking/bookedSlots', method: 'get', params: { courtId, bookingDate } })
}

// 用户端 - 订单评价
export function reviewBooking(data) {
    return request({ url: '/gym/booking/review', method: 'post', data })
}
