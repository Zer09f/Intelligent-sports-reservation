package com.gymsys.common.utils;

/**
 * 密码工具类
 * 
 * @author gymsys
 */
public class PasswordUtils
{
    /**
     * 密码强度等级
     */
    public enum PasswordStrength
    {
        WEAK("弱", "密码强度较弱，建议使用数字+字母组合"),
        MEDIUM("中", "密码强度中等，建议使用数字+字母+特殊字符"),
        STRONG("强", "密码强度强，安全性高");

        private final String level;
        private final String description;

        PasswordStrength(String level, String description)
        {
            this.level = level;
            this.description = description;
        }

        public String getLevel()
        {
            return level;
        }

        public String getDescription()
        {
            return description;
        }
    }

    /**
     * 检测密码强度
     * 
     * @param password 密码
     * @return 密码强度
     */
    public static PasswordStrength checkStrength(String password)
    {
        if (StringUtils.isEmpty(password))
        {
            return PasswordStrength.WEAK;
        }

        int length = password.length();
        boolean hasDigit = false;
        boolean hasLetter = false;
        boolean hasSpecialChar = false;

        for (char c : password.toCharArray())
        {
            if (Character.isDigit(c))
            {
                hasDigit = true;
            }
            else if (Character.isLetter(c))
            {
                hasLetter = true;
            }
            else
            {
                hasSpecialChar = true;
            }
        }

        // 统计字符类型数量
        int typeCount = 0;
        if (hasDigit) typeCount++;
        if (hasLetter) typeCount++;
        if (hasSpecialChar) typeCount++;

        // 强度判断规则
        if (length >= 9 && typeCount == 3)
        {
            // 长度≥9且包含数字+字母+特殊字符
            return PasswordStrength.STRONG;
        }
        else if ((length >= 9 && typeCount >= 1) || (length >= 5 && length <= 8 && typeCount >= 2))
        {
            // 长度≥9且至少一种类型，或长度5-8且至少两种类型
            return PasswordStrength.MEDIUM;
        }
        else
        {
            // 其他情况：仅数字、仅字母、纯特殊字符、长度不足等
            return PasswordStrength.WEAK;
        }
    }

    /**
     * 检查密码是否符合最低强度要求（至少中等强度）
     * 
     * @param password 密码
     * @return 是否符合要求
     */
    public static boolean meetsMinimumRequirement(String password)
    {
        PasswordStrength strength = checkStrength(password);
        return strength == PasswordStrength.MEDIUM || strength == PasswordStrength.STRONG;
    }

    /**
     * 获取密码强度说明
     * 
     * @param password 密码
     * @return 强度说明
     */
    public static String getStrengthDescription(String password)
    {
        PasswordStrength strength = checkStrength(password);
        return strength.getDescription();
    }
}
