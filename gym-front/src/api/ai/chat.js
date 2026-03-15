import request from '@/utils/request'

// 查询聊天历史记录
export function getChatHistory(memoryId) {
    return request({
        url: '/ai/chat/history',
        method: 'get',
        params: { memoryId }
    })
}

// 流式聊天
export function streamChat(data, config) {
    return request({
        url: '/ai/chat/stream',
        method: 'post',
        data: data,
        ...config
    })
}
