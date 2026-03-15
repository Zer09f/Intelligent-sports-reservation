<template>
  <div class="floating-ai-assistant">
    <!-- ===== Premium Chat Window ===== -->
    <transition name="chat-window-pop">
      <div 
        v-if="showChat"
        class="chat-window"
        :class="chatWindowSide"
        :style="{ 
          top: chatWindowPos.top, 
          left: chatWindowPos.left,
          right: chatWindowPos.right,
          bottom: chatWindowPos.bottom,
          transformOrigin: chatTransformOrigin
        }"
      >
        <!-- Header with Glassmorphism -->
        <div class="chat-header">
          <div class="header-main">
            <div class="ai-status-indicator">
              <div class="pulse-dot"></div>
              <span class="status-ready">Live AI</span>
            </div>
            <h3 class="header-title">GymSys 智能管家</h3>
          </div>
          <button class="close-chat-btn" @click="closeChat">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
          </button>
        </div>

        <!-- Chat Content Area -->
        <div class="chat-body">
          <div v-if="loadingHistory" class="history-loader">
            <div class="spinner"></div>
            <span>同步对话记录...</span>
          </div>

          <div class="messages-viewport" ref="messagesContainer">
            <!-- Combined Message Loop -->
            <div 
              v-for="(msg, idx) in allMessages" 
              :key="idx"
              class="message-row"
              :class="[msg.type, { 'msg-anim': !msg.isHistory }]"
            >
              <div class="avatar-box" v-if="msg.type === 'bot'">
                <div class="ai-avatar">
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2z"></path><path d="M12 8v4"></path><path d="M12 16h.01"></path></svg>
                </div>
              </div>

              <div class="bubble-wrapper">
                <div class="message-bubble">
                  <div v-if="msg.isTyping && !msg.content" class="typing-dots">
                    <span></span><span></span><span></span>
                  </div>
                  <div v-else class="bubble-content">{{ formatMessageContent(msg.content) }}</div>
                </div>
                <!-- Optional: Message timestamp or status could go here -->
              </div>

              <div class="avatar-box user-box" v-if="msg.type === 'user'">
                <div class="user-avatar-circle">
                  <img :src="userAvatar" v-if="userAvatar" />
                  <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                </div>
              </div>
            </div>
          </div>

          <!-- Quick Actions -->
          <div class="quick-actions-bar" v-if="showQuickQuestions">
            <button 
              v-for="q in quickQuestions" 
              :key="q"
              class="quick-btn"
              @click="sendQuickQuestion(q)"
            >
              {{ q }}
            </button>
          </div>
        </div>

        <!-- Better Input Area -->
        <div class="chat-footer">
          <div class="input-container">
            <textarea 
              v-model="inputMessage"
              placeholder="询问有关场馆、预约或建议..."
              @keydown.enter.prevent="sendMessage"
              :disabled="isLoading"
              rows="1"
              ref="inputRef"
              @input="adjustTextarea"
            ></textarea>
            <button 
              class="send-btn" 
              :disabled="!inputMessage.trim() || isLoading"
              @click="sendMessage"
            >
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="22 2 11 13 22 2"></polyline><polygon points="22 2 15 22 11 13 2 9 22 2"></polygon></svg>
            </button>
          </div>
        </div>
      </div>
    </transition>

    <!-- ===== Modern Floating Button ===== -->
    <div
      class="ai-trigger-btn"
      ref="buttonRef"
      :class="{ 'btn-open': showChat, 'is-dragging': isDragging }"
      :style="{ 
        top: buttonPos.top + 'px', 
        left: buttonPos.left + 'px',
        transition: isDragging ? 'none' : 'all 0.5s cubic-bezier(0.19, 1, 0.22, 1)'
      }"
      @mousedown="handleMouseDown"
      @touchstart="handleTouchStart"
      @click="handleClick"
    >
      <div class="btn-glow"></div>
      <div class="btn-inner">
        <svg v-if="!showChat" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="trigger-icon"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path></svg>
        <svg v-else viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" class="trigger-icon"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
      </div>
      <div class="unread-badge" v-if="hasUnreadMessages"></div>
    </div>

    <!-- Payment Confirmation - Kept but restyled slightly in JS/CSS if needed -->
    <el-dialog
      v-model="payConfirmVisible"
      title="智能快捷支付"
      width="400px"
      append-to-body
      custom-class="premium-pay-dialog"
      align-center
    >
      <div v-if="paymentInfo" class="payment-preview-card">
        <div class="v-name">{{ paymentInfo.venueName }}</div>
        <div class="v-court">{{ paymentInfo.courtName }}</div>
        <div class="v-grid">
          <div class="v-cell"><label>日期</label><span>{{ paymentInfo.bookingDate }}</span></div>
          <div class="v-cell"><label>时段</label><span>{{ paymentInfo.timeSlot }}</span></div>
        </div>
        <div class="v-total">
          <span class="v-label">支付总额</span>
          <span class="v-price">¥{{ paymentInfo.amount }}</span>
        </div>
        
        <div class="pay-selector">
          <div class="method-pill" :class="{ active: payMethod === 1 }" @click="payMethod = 1">
            <img src="https://img.icons8.com/color/48/000000/weixing.png" />
            <span>微信</span>
          </div>
          <div class="method-pill" :class="{ active: payMethod === 2 }" @click="payMethod = 2">
            <img src="https://img.icons8.com/color/48/000000/alipay.png" />
            <span>支付宝</span>
          </div>
        </div>
      </div>
      <template #footer>
        <div class="pay-actions">
          <button class="pay-cancel-btn" @click="payConfirmVisible = false">取消</button>
          <button class="pay-confirm-btn" @click="confirmPayment" :loading="isPaying">立即结算</button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, watch, nextTick, computed, onMounted, onUnmounted, reactive } from 'vue'
import { ElMessage } from 'element-plus'
import { getToken } from '@/utils/auth'
import useUserStore from '@/store/modules/user'
import { getChatHistory } from '@/api/ai/chat'
import defAva from '@/assets/images/profile.jpg'

const userStore = useUserStore()
const userAvatar = computed(() => userStore.avatar || defAva)

// UI State
const showChat = ref(false)
const inputMessage = ref('')
const currentMessages = ref([])
const historyMessages = ref([])
const hasUnreadMessages = ref(false)
const messagesContainer = ref(null)
const inputRef = ref(null)
const isLoading = ref(false)
const loadingHistory = ref(false)

// Combined messages for easier rendering
const allMessages = computed(() => {
  return [
    ...historyMessages.value.map(m => ({ ...m, isHistory: true })),
    ...currentMessages.value.map(m => ({ ...m, isHistory: false }))
  ]
})

// Payment Data
const payConfirmVisible = ref(false)
const paymentInfo = ref(null)
const payMethod = ref(1)
const isPaying = ref(false)

// Drag & Drop State
const buttonRef = ref(null)
const isDragging = ref(false)
const dragStartTime = ref(0)
const buttonPos = ref({ top: window.innerHeight - 100, left: window.innerWidth - 80 })
const startPos = ref({ x: 0, y: 0 })
const offset = ref({ x: 0, y: 0 })
const side = ref('right')

const quickQuestions = ['今日热门场馆推荐', '如何取消预约', '场馆营业时间查询']
const showQuickQuestions = computed(() => allMessages.value.length === 0)

// Positioning Logic
const CHAT_WIDTH = 380
const CHAT_HEIGHT = 560

const chatWindowPos = computed(() => {
  const btnSize = 64
  const padding = 20
  const pos = { top: 'auto', left: 'auto', right: 'auto', bottom: 'auto' }

  if (side.value === 'right') {
    pos.right = (window.innerWidth - buttonPos.value.left - btnSize) + 'px'
  } else {
    pos.left = buttonPos.value.left + 'px'
  }

  const spaceAbove = buttonPos.value.top
  const spaceBelow = window.innerHeight - (buttonPos.value.top + btnSize)
  
  if (spaceAbove < CHAT_HEIGHT + 20 && spaceBelow > spaceAbove) {
    pos.top = (buttonPos.value.top + btnSize + 12) + 'px'
  } else {
    pos.bottom = (window.innerHeight - buttonPos.value.top) + 'px'
  }
  return pos
})

const chatTransformOrigin = computed(() => {
  const vPart = chatWindowPos.value.top !== 'auto' ? 'top' : 'bottom'
  const hPart = side.value === 'right' ? 'right' : 'left'
  return `${vPart} ${hPart}`
})

const chatWindowSide = computed(() => side.value === 'right' ? 'side-right' : 'side-left')

// Lifecycle
onMounted(() => {
  window.addEventListener('resize', handleResize)
  window.addEventListener('ai-trigger-payment', (e) => {
    if (e.detail?.bookingNo) triggerPayment(e.detail.bookingNo)
  })
  handleResize()
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
})

// Handlers
const handleResize = () => {
  const btnSize = 64
  const padding = 20
  if (side.value === 'left') {
    buttonPos.value.left = padding
  } else {
    buttonPos.value.left = window.innerWidth - btnSize - padding
  }
  buttonPos.value.top = Math.min(buttonPos.value.top, window.innerHeight - btnSize - padding)
}

const toggleChat = async () => {
  showChat.value = !showChat.value
  if (showChat.value) {
    hasUnreadMessages.value = false
    await loadHistory()
    nextTick(() => {
      scrollToBottom()
      inputRef.value?.focus()
    })
  }
}

const closeChat = () => showChat.value = false

const loadHistory = async () => {
  if (historyMessages.value.length > 0) return
  loadingHistory.value = true
  try {
    const memoryId = userStore.id || 1
    const res = await getChatHistory(memoryId)
    if (res.code === 200) {
      historyMessages.value = (res.data || []).map(item => ({
        type: (item.type || 'ai').toLowerCase() === 'user' ? 'user' : 'bot',
        content: item.content
      }))
    }
  } catch (e) {
    console.error('History failed:', e)
  } finally {
    loadingHistory.value = false
    nextTick(() => scrollToBottom())
  }
}

const sendMessage = () => {
  if (!inputMessage.value.trim() || isLoading.value) return
  const msg = inputMessage.value.trim()
  inputMessage.value = ''
  if (inputRef.value) inputRef.value.style.height = 'auto'
  sendRequest(msg)
}

const sendQuickQuestion = (q) => {
  if (isLoading.value) return
  sendRequest(q)
}

const sendRequest = async (message) => {
  if (isLoading.value) return
  isLoading.value = true
  currentMessages.value.push({ type: 'user', content: message, isTyping: false })
  
  const botMsg = reactive({ type: 'bot', content: '', isTyping: true })
  currentMessages.value.push(botMsg)
  scrollToBottom()

  const memoryId = userStore.id || 1
  const baseUrl = import.meta.env.VITE_APP_BASE_API
  
  try {
    const response = await fetch(`${baseUrl}/ai/chat/stream`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + getToken()
      },
      body: JSON.stringify({ memoryId, message })
    })

    if (!response.ok) throw new Error(`HTTP error! status: ${response.status}`)
    
    const reader = response.body.getReader()
    const decoder = new TextDecoder()
    let partialLine = ''

    while (true) {
      const { value, done } = await reader.read()
      if (done) break
      
      const chunk = decoder.decode(value, { stream: true })
      const combined = partialLine + chunk
      const lines = combined.split('\n')
      partialLine = lines.pop()

      for (const line of lines) {
        let actualContent = null
        if (line.startsWith('data:')) {
          const raw = line.substring(5)
          actualContent = raw.startsWith(' ') ? raw.substring(1) : raw
        } else if (line.trim()) {
          // 兜底处理非 data: 前缀的数据
          actualContent = line
        }

        if (actualContent !== null && actualContent !== '[DONE]') {
          botMsg.content += actualContent
          botMsg.isTyping = false
          scrollToBottom()
        }
      }
    }

    // 处理残余片段
    if (partialLine) {
      let finalContent = null
      if (partialLine.startsWith('data:')) {
        const raw = partialLine.substring(5)
        finalContent = raw.startsWith(' ') ? raw.substring(1) : raw
      } else if (partialLine.trim()) {
        finalContent = partialLine
      }
      if (finalContent !== null && finalContent !== '[DONE]') {
        botMsg.content += finalContent
      }
    }
    
    isLoading.value = false
    botMsg.isTyping = false
    checkCommands(botMsg)
  } catch (err) {
    console.error('AI Fetch Stream Error:', err)
    botMsg.content = botMsg.content || '实在抱歉，我遇到了网络异常...'
    botMsg.isTyping = false
    isLoading.value = false
    scrollToBottom()
  }
}

const checkCommands = (msg) => {
  if (msg.content?.includes('PAYMENT_CONFIRM:')) {
    try {
      const jsonStr = msg.content.substring(msg.content.indexOf('PAYMENT_CONFIRM:') + 16)
      paymentInfo.value = JSON.parse(jsonStr)
      payConfirmVisible.value = true
      msg.content = msg.content.replace(/PAYMENT_CONFIRM:\{.*\}/g, '已为您查询到订单详情，请核实并进行支付确认。')
    } catch {}
  }
}

const confirmPayment = () => {
  if (!paymentInfo.value) return
  const methodName = payMethod.value === 1 ? '微信支付' : '支付宝'
  const msg = `确认支付订单 ${paymentInfo.value.bookingNo}，方式：${methodName}`
  payConfirmVisible.value = false
  sendRequest(msg)
}

const triggerPayment = (bookingNo) => {
  if (!showChat.value) toggleChat()
  inputMessage.value = `我要支付订单 ${bookingNo}`
  sendMessage()
}

// Drag logic
const handleMouseDown = (e) => {
  isDragging.value = true
  dragStartTime.value = Date.now()
  startPos.value = { x: e.clientX, y: e.clientY }
  offset.value = { x: e.clientX - buttonPos.value.left, y: e.clientY - buttonPos.value.top }
  window.addEventListener('mousemove', handleMouseMove)
  window.addEventListener('mouseup', handleMouseUp)
}

const handleTouchStart = (e) => {
  const t = e.touches[0]
  isDragging.value = true
  dragStartTime.value = Date.now()
  startPos.value = { x: t.clientX, y: t.clientY }
  offset.value = { x: t.clientX - buttonPos.value.left, y: t.clientY - buttonPos.value.top }
  window.addEventListener('touchmove', handleTouchMove)
  window.addEventListener('touchend', handleTouchEnd)
}

const handleMouseMove = (e) => updatePosition(e.clientX, e.clientY)
const handleTouchMove = (e) => updatePosition(e.touches[0].clientX, e.touches[0].clientY)

const updatePosition = (x, y) => {
  if (!isDragging.value) return
  let nx = x - offset.value.x
  let ny = y - offset.value.y
  const b = 64, p = 12
  nx = Math.max(p, Math.min(nx, window.innerWidth - b - p))
  ny = Math.max(p, Math.min(ny, window.innerHeight - b - p))
  buttonPos.value = { top: ny, left: nx }
}

const handleMouseUp = () => { finishDragging(); window.removeEventListener('mousemove', handleMouseMove); window.removeEventListener('mouseup', handleMouseUp); }
const handleTouchEnd = () => { finishDragging(); window.removeEventListener('touchmove', handleTouchMove); window.removeEventListener('touchend', handleTouchEnd); }

const finishDragging = () => {
  isDragging.value = false
  const b = 64, p = 20
  if (buttonPos.value.left + b/2 < window.innerWidth/2) {
    buttonPos.value.left = p; side.value = 'left'
  } else {
    buttonPos.value.left = window.innerWidth - b - p; side.value = 'right'
  }
}

const handleClick = (e) => {
  const d = Math.sqrt(Math.pow(startPos.value.x - e.clientX, 2) + Math.pow(startPos.value.y - e.clientY, 2))
  if (d > 5 || (Date.now() - dragStartTime.value > 200)) return
  toggleChat()
}

const adjustTextarea = (e) => {
  const el = e.target
  el.style.height = 'auto'
  el.style.height = (el.scrollHeight) + 'px'
  if (el.scrollHeight > 120) el.style.overflowY = 'auto'
}

const formatMessageContent = (c) => {
  if (!c) return ''
  // 只转义 HTML 关键字符，而不是暴力删除所有标签，保留数学符号等
  return c.replace(/&/g, '&amp;')
          .replace(/</g, '&lt;')
          .replace(/>/g, '&gt;')
}
const scrollToBottom = () => {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
      // 双重保险：针对复杂渲染进行二次校准
      setTimeout(() => {
        if (messagesContainer.value) {
          messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
        }
      }, 50)
    }
  })
}

watch([allMessages], scrollToBottom)
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Barlow:wght@400;500;600;700&display=swap');

.floating-ai-assistant {
  position: fixed;
  z-index: 10000;
  top: 0; left: 0; width: 0; height: 0;
  font-family: 'Barlow', 'PingFang SC', sans-serif;
}

/* ===== Floating Button ===== */
.ai-trigger-btn {
  position: fixed;
  width: 64px; height: 64px;
  cursor: grab;
  pointer-events: auto;
  z-index: 10001;
}

.btn-inner {
  width: 100%; height: 100%;
  background: linear-gradient(135deg, #1E3A8A, #3B82F6);
  border-radius: 50%;
  display: flex;
  align-items: center; justify-content: center;
  color: white;
  box-shadow: 0 8px 32px rgba(30,58,138,0.3);
  position: relative;
  z-index: 2;
  transition: transform 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

.ai-trigger-btn:hover .btn-inner { transform: scale(1.1); }

.btn-glow {
  position: absolute;
  top: 0; left: 0; width: 100%; height: 100%;
  background: radial-gradient(circle, #60A5FA 0%, transparent 70%);
  border-radius: 50%;
  opacity: 0.6;
  animation: btn-pulse 2s infinite;
}

@keyframes btn-pulse {
  0% { transform: scale(1); opacity: 0.6; }
  50% { transform: scale(1.4); opacity: 0; }
  100% { transform: scale(1); opacity: 0.6; }
}

.trigger-icon { width: 26px; height: 26px; }
.unread-badge {
  position: absolute;
  top: 2px; right: 2px;
  width: 14px; height: 14px;
  background: #F97316;
  border: 2px solid white;
  border-radius: 50%;
  z-index: 3;
}

/* ===== Chat Window ===== */
.chat-window {
  position: fixed;
  width: 380px; height: 600px;
  background: rgba(255, 255, 255, 0.8);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.3);
  border-radius: 24px;
  box-shadow: 0 20px 50px rgba(0,0,0,0.15);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  pointer-events: auto;
}

.chat-header {
  padding: 20px 24px;
  background: rgba(255, 255, 255, 0.4);
  border-bottom: 1px solid rgba(0,0,0,0.05);
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.ai-status-indicator {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
}

.status-ready { font-size: 11px; font-weight: 700; color: #10B981; text-transform: uppercase; letter-spacing: 0.5px; }

.pulse-dot {
  width: 8px; height: 8px;
  background: #10B981;
  border-radius: 50%;
  animation: dot-pulse 1.5s infinite;
}

@keyframes dot-pulse {
  0% { box-shadow: 0 0 0 0 rgba(16,185,129,0.7); }
  70% { box-shadow: 0 0 0 8px rgba(16,185,129,0); }
  100% { box-shadow: 0 0 0 0 rgba(16,185,129,0); }
}

.header-title { font-size: 18px; font-weight: 800; color: #0F172A; margin: 0; }

.close-chat-btn {
  background: rgba(0,0,0,0.05);
  border: none;
  width: 32px; height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center; justify-content: center;
  color: #64748B;
  cursor: pointer;
  transition: all 0.2s;
}
.close-chat-btn:hover { background: rgba(0,0,0,0.1); color: #0F172A; }
.close-chat-btn svg { width: 14px; height: 14px; }

.chat-body {
  flex: 1;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  padding: 20px 0;
}

.messages-viewport {
  flex: 1;
  overflow-y: auto;
  padding: 0 24px;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.messages-viewport::-webkit-scrollbar { width: 4px; }
.messages-viewport::-webkit-scrollbar-thumb { background: rgba(0,0,0,0.1); border-radius: 10px; }

.message-row { display: flex; gap: 12px; }
.message-row.user { justify-content: flex-end; }

.avatar-box { flex-shrink: 0; margin-top: 4px; }

.ai-avatar {
  width: 32px; height: 32px;
  background: #EFF6FF;
  color: #3B82F6;
  border-radius: 10px;
  display: flex;
  align-items: center; justify-content: center;
}
.ai-avatar svg { width: 18px; height: 18px; }

.user-avatar-circle {
  width: 32px; height: 32px;
  border-radius: 50%;
  overflow: hidden;
  border: 1.5px solid #3B82F6;
}
.user-avatar-circle img { width: 100%; height: 100%; object-fit: cover; }
.user-avatar-circle svg { width: 18px; height: 18px; color: #3B82F6; margin: 6px; }

.message-bubble {
  max-width: 260px;
  padding: 12px 16px;
  font-size: 14px;
  line-height: 1.5;
  box-shadow: 0 4px 12px rgba(0,0,0,0.03);
}

.bot .message-bubble {
  background: white;
  color: #334155;
  border-radius: 0 16px 16px 16px;
  border: 1px solid rgba(0,0,0,0.04);
}

.user .message-bubble {
  background: linear-gradient(135deg, #1E3A8A, #3B82F6);
  color: white;
  border-radius: 16px 0 16px 16px;
}

/* typing anim */
.typing-dots { display: flex; gap: 4px; padding: 4px 0; }
.typing-dots span { width: 6px; height: 6px; background: #94A3B8; border-radius: 50%; opacity: 0.4; animation: typing-bounce 1.4s infinite; }
.typing-dots span:nth-child(2) { animation-delay: 0.2s; }
.typing-dots span:nth-child(3) { animation-delay: 0.4s; }

@keyframes typing-bounce { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-4px); opacity: 0.8; } }

.msg-anim { animation: msg-slide 0.4s cubic-bezier(0.23, 1, 0.32, 1) both; }
@keyframes msg-slide { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }

.quick-actions-bar {
  padding: 12px 24px 0;
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.quick-btn {
  background: white;
  border: 1px solid #E2E8F0;
  padding: 8px 14px;
  border-radius: 50px;
  font-size: 12px;
  color: #64748B;
  cursor: pointer;
  transition: all 0.2s;
}
.quick-btn:hover { border-color: #3B82F6; color: #1E3A8A; background: #F8FAFF; transform: translateY(-1px); }

.chat-footer {
  padding: 16px 24px 24px;
  background: white;
}

.input-container {
  background: #F1F5F9;
  border-radius: 16px;
  display: flex;
  align-items: flex-end;
  padding: 10px 14px;
  transition: all 0.2s;
  border: 1.5px solid transparent;
}

.input-container:focus-within { background: white; border-color: #3B82F6; box-shadow: 0 4px 12px rgba(59,130,246,0.1); }

textarea {
  flex: 1;
  background: transparent;
  border: none;
  outline: none;
  font-family: inherit;
  font-size: 14px;
  color: #0F172A;
  resize: none;
  max-height: 120px;
  padding: 4px 0;
}

.send-btn {
  background: #1E3A8A;
  color: white;
  border: none;
  width: 32px; height: 32px;
  border-radius: 10px;
  display: flex;
  align-items: center; justify-content: center;
  cursor: pointer;
  margin-left: 10px;
  transition: all 0.2s;
}
.send-btn:disabled { background: #94A3B8; cursor: not-allowed; }
.send-btn:hover:not(:disabled) { background: #3B82F6; transform: scale(1.05); }
.send-btn svg { width: 16px; height: 16px; }

/* Transitions */
.chat-window-pop-enter-active { animation: pop-in 0.5s cubic-bezier(0.19, 1, 0.22, 1); }
.chat-window-pop-leave-active { animation: pop-in 0.3s cubic-bezier(0.19, 1, 0.22, 1) reverse; }

@keyframes pop-in {
  from { opacity: 0; transform: scale(0.8) translateY(20px); }
  to { opacity: 1; transform: scale(1) translateY(0); }
}

/* Payment Dialog Premium */
.payment-preview-card { text-align: left; }
.v-name { font-size: 20px; font-weight: 800; color: #1E3A8A; margin-bottom: 2px; }
.v-court { font-size: 14px; color: #64748B; margin-bottom: 20px; }
.v-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 24px; }
.v-cell label { display: block; font-size: 11px; text-transform: uppercase; color: #94A3B8; font-weight: 700; margin-bottom: 4px; }
.v-cell span { font-size: 14px; font-weight: 600; color: #0F172A; }
.v-total { background: #F8FAFF; padding: 16px; border-radius: 12px; display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
.v-label { font-size: 14px; font-weight: 700; color: #475569; }
.v-price { font-size: 24px; font-weight: 800; color: #F97316; }

.pay-selector { display: flex; gap: 12px; }
.method-pill { flex: 1; border: 2px solid #F1F5F9; border-radius: 14px; padding: 12px; display: flex; align-items: center; justify-content: center; gap: 10px; cursor: pointer; transition: all 0.2s; }
.method-pill img { width: 20px; }
.method-pill span { font-size: 14px; font-weight: 600; color: #64748B; }
.method-pill.active { border-color: #3B82F6; background: #EFF6FF; }
.method-pill.active span { color: #1E3A8A; }

.pay-actions { display: grid; grid-template-columns: 100px 1fr; gap: 12px; padding-top: 10px; }
.pay-cancel-btn { padding: 12px; background: #F1F5F9; border: none; border-radius: 12px; font-weight: 700; color: #64748B; cursor: pointer; }
.pay-confirm-btn { padding: 12px; background: #1E3A8A; border: none; border-radius: 12px; font-weight: 700; color: white; cursor: pointer; }
</style>
