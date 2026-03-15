/**
 * 密码强度检测工具函数
 */

/**
 * 检测密码强度
 * @param {string} password 密码
 * @returns {object} {level: 'weak'|'medium'|'strong', text: '弱'|'中'|'强', color: string, percentage: number}
 */
export function checkPasswordStrength(password) {
  if (!password) {
    return { level: 'weak', text: '弱', color: '#f56c6c', percentage: 0 }
  }

  const length = password.length
  let hasDigit = false
  let hasLetter = false
  let hasSpecialChar = false

  for (let i = 0; i < password.length; i++) {
    const c = password[i]
    if (/\d/.test(c)) {
      hasDigit = true
    } else if (/[a-zA-Z]/.test(c)) {
      hasLetter = true
    } else {
      hasSpecialChar = true
    }
  }

  // 统计字符类型数量
  let typeCount = 0
  if (hasDigit) typeCount++
  if (hasLetter) typeCount++
  if (hasSpecialChar) typeCount++

  // 强度判断规则
  if (length >= 9 && typeCount === 3) {
    // 长度≥9且包含数字+字母+特殊字符
    return { level: 'strong', text: '强', color: '#67c23a', percentage: 100 }
  } else if ((length >= 9 && typeCount >= 1) || (length >= 5 && length <= 8 && typeCount >= 2)) {
    // 长度≥9且至少一种类型，或长度5-8且至少两种类型
    return { level: 'medium', text: '中', color: '#e6a23c', percentage: 66 }
  } else {
    // 其他情况：仅数字、仅字母、纯特殊字符、长度不足等
    return { level: 'weak', text: '弱', color: '#f56c6c', percentage: 33 }
  }
}

/**
 * 检查密码是否符合最低强度要求（至少中等强度）
 * @param {string} password 密码
 * @returns {boolean}
 */
export function meetsMinimumRequirement(password) {
  const strength = checkPasswordStrength(password)
  return strength.level === 'medium' || strength.level === 'strong'
}
