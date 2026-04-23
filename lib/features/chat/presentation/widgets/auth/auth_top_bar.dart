import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:promptly/core/theme/app_colors.dart';
import 'package:promptly/core/theme/theme_cubit.dart';
import 'package:promptly/core/theme/locale_cubit.dart';
import 'package:promptly/l10n/app_localizations.dart'; // 🟢 استدعاء عقل اللغة

class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!; // 🟢 السحب

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // زرار اللغة
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              // 🟢 ربطنا تغيير اللغة بالكيوبيت مباشرة!
              context.read<LocaleCubit>().toggleLanguage();
            },
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded, 
                    size: 20, 
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.languageToggle, // 🟢 الترجمة (بيكتب English لو التطبيق عربي والعكس)
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600, 
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.sync_alt_rounded, // غيرتلك السهم لعلامة تبديل (أشيك)
                    size: 16, 
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // زرار المود
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(50),
            onTap: () {
              context.read<ThemeCubit>().toggleTheme(isDark); 
            },
            child: Ink(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: anim, 
                  child: ScaleTransition(scale: anim, child: child),
                ),
                child: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  key: ValueKey(isDark),
                  color: isDark ? Colors.amber : const Color(0xFF3949AB),
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}