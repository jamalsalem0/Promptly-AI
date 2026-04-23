import 'package:flutter/material.dart';
import 'package:promptly/core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        width: 110,
        height: 110,
        // 🟢 1. ظل خفيف موجه للأسفل (عشان يدي عمق من غير ما يفرش على الكلام)
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.5) : AppColors.primary.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8), // الظل نازل لتحت بس
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🟢 2. إطار متدرج فخم (عامل زي الخاتم حوالين اللوجو)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.2),
                    AppColors.primary.withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            
            // 🟢 3. خلفية اللوجو (أصغر من الإطار بـ 4 بيكسل عشان الإطار يبان)
            Container(
              width: 106, 
              height: 106,
              padding: const EdgeInsets.all(14), // مسافة تخلي اللوجو يتنفس
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF1E1E2C) : Colors.white,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/app_icon.png',
                  fit: BoxFit.contain,
                  // 🟢 أيقونة احتياطية شيك لو الصورة متأخرة أو مسارها غلط
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.auto_awesome_rounded, 
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}