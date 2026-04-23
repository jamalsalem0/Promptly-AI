import 'package:flutter/material.dart';

class AppColors {
  // 🟣 الألوان الأساسية (Indigo - عصري جداً ومميز لتطبيقات الـ AI)
  static const Color primary = Color(0xFF6366F1); 
  static const Color primaryDark = Color(0xFF4338CA); 
  static const Color error = Color(0xFFEF4444);
  static const Color transparent = Colors.transparent;

  // ⚪ ألوان الـ Light Mode (ألوان نقية ومريحة للعين)
  // الخلفية أبيض مائل للرمادي الفاتح جداً، والرسائل أبيض ناصع عشان تبرز
  static const Color backgroundLight = Color(0xFFF8FAFC); 
  static const Color surfaceLight = Color(0xFFFFFFFF); 
  static const Color borderLight = Color(0xFFE2E8F0); 
  
  static const Color textPrimaryLight = Color(0xFF0F172A); // أسود مطفي (أشيك من الأسود الصريح)
  static const Color textSecondaryLight = Color(0xFF64748B);

  // ⚫ ألوان الـ Dark Mode (عميقة واحترافية - Dark Slate)
  // استخدمنا الأسود الكحلي بدل الرمادي الميت، بيدي فخامة خيالية
  static const Color backgroundDark = Color(0xFF0B0F19); 
  static const Color surfaceDark = Color(0xFF151E2E); // درجة أفتح للرسائل والكروت
  static const Color borderDark = Color(0xFF2A374A);
  
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
}