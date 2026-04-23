import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    required bool isError,
  }) {
    // إخفاء أي سناك بار قديمة عشان ميتراكموش فوق بعض
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            // 🟢 أيقونة معبرة (خطأ أو نجاح)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // 🟢 نص الرسالة
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        // 🟢 الألوان (أحمر للخطأ، وأخضر للنجاح)
        backgroundColor: isError ? AppColors.error : const Color(0xFF00C853),
        behavior: SnackBarBehavior.floating, // عشان تكون عائمة مش لازقة تحت
        margin: const EdgeInsets.only(bottom: 24, left: 20, right: 20), // مسافات من الشاشة
        elevation: 8, // ظل خفيف
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // حواف دائرية فخمة
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}