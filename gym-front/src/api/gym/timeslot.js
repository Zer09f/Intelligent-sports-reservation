import request from '@/utils/request'

// 查询场馆时段库存列表
export function listTimeslot(query) {
    return request({
        url: '/gym/timeslot/list',
        method: 'get',
        params: query
    })
}

// 查询场馆时段库存详细
export function getTimeslot(slotId) {
    return request({
        url: '/gym/timeslot/' + slotId,
        method: 'get'
    })
}

// 修改场馆时段库存
export function updateTimeslot(data) {
    return request({
        url: '/gym/timeslot',
        method: 'put',
        data: data
    })
}

// 删除场馆时段库存
export function delTimeslot(slotId) {
    return request({
        url: '/gym/timeslot/' + slotId,
        method: 'delete'
    })
}

// 批量生成时段（按场地+日期范围）
export function generateTimeslot(data) {
    return request({
        url: '/gym/timeslot/generate',
        method: 'post',
        data: data
    })
}

// 批量关闭时段（空闲→已关闭）
export function closeTimeslot(data) {
    return request({
        url: '/gym/timeslot/close',
        method: 'put',
        data: data
    })
}

// 批量开放时段（已关闭→空闲）
export function openTimeslot(data) {
    return request({
        url: '/gym/timeslot/open',
        method: 'put',
        data: data
    })
}

// 释放锁定时段（锁定→空闲）
export function releaseTimeslot(data) {
    return request({
        url: '/gym/timeslot/release',
        method: 'put',
        data: data
    })
}
