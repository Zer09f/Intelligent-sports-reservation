import request from '@/utils/request'

// 查询所有运动类型列表
export function listSportType(query) {
    return request({
        url: '/gym/sportType/list',
        method: 'get',
        params: query
    })
}
