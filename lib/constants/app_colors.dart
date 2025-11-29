import 'package:flutter/material.dart';

class AppColors {
  // الألوان الأساسية الفاخرة
  static const Color primary = Color(0xFF1F3A93); // أزرق داكن فاخر
  static const Color primaryLight = Color(0xFF2E5FD8); // أزرق فاتح
  static const Color primaryDark = Color(0xFF162B6F); // أزرق داكن جداً
  
  // الألوان الثانوية
  static const Color secondary = Color(0xFFFFB800); // ذهبي
  static const Color accent = Color(0xFF00D4FF); // سماوي
  
  // ألوان الحالات
  static const Color success = Color(0xFF10B981); // أخضر
  static const Color error = Color(0xFFEF4444); // أحمر
  static const Color warning = Color(0xFFF59E0B); // برتقالي
  static const Color info = Color(0xFF3B82F6); // أزرق
  
  // ألوان النصوص
  static const Color textPrimary = Color(0xFF1F2937); // رمادي داكن
  static const Color textSecondary = Color(0xFF6B7280); // رمادي متوسط
  static const Color textLight = Color(0xFF9CA3AF); // رمادي فاتح
  static const Color textWhite = Color(0xFFFFFFFF); // أبيض
  
  // ألوان الخلفيات
  static const Color background = Color(0xFFF9FAFB); // رمادي فاتح جداً
  static const Color surface = Color(0xFFFFFFFF); // أبيض
  static const Color surfaceVariant = Color(0xFFF3F4F6); // رمادي فاتح
  
  // ألوان الحدود
  static const Color border = Color(0xFFE5E7EB); // رمادي فاتح
  static const Color borderLight = Color(0xFFF3F4F6); // رمادي فاتح جداً
  
  // تدرجات لونية
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient errorGradient = LinearGradient(
    colors: [error, Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
