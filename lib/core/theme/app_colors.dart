import 'package:flutter/material.dart';

/// ألوان هوية CarDoc (CLAUDE.md §٣).
abstract final class AppColors {
  // الألوان الرئيسية
  static const navy = Color(0xFF03195B); // النصوص والعناوين
  static const royal = Color(0xFF0B2CB1); // الحدود المهمة
  static const primary = Color(0xFF1951FC); // الأزرار الرئيسية
  static const accent = Color(0xFF3781FC); // التفاصيل
  static const sky = Color(0xFFCBE9FD); // الخلفيات الهادئة

  // الألوان المساعدة
  static const skyLight = Color(0xFFEAF5FE);
  static const slate = Color(0xFF4A5B85);
  static const slateDark = Color(0xFF2E3D66);
  static const skyMuted = Color(0xFFA9C8F5);

  static const white = Color(0xFFFFFFFF);

  // ألوان حالة التذكير (للتنبيهات فقط)
  static const overdueDot = Color(0xFFD92D20);
  static const overdueText = Color(0xFFB42318);
  static const soonDot = Color(0xFFF5A524);
  static const soonText = Color(0xFF93370D);
  static const onTimeDot = Color(0xFF12B76A);
  static const onTimeText = Color(0xFF05603A);

  // صندوق التنبيه الهادئ (تنبيه البريد المزعج في 01b-OTP.html)
  static const noticeBg = Color(0xFFFFFAEB);
  static const noticeBorder = Color(0xFFFEDF89);

  // خلفية خانات رمز التحقق النشطة (01b-OTP.html)
  static const inputActiveBg = Color(0xFFF5FAFF);
}
