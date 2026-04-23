import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:promptly/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';

class WelcomeView extends StatelessWidget {
  final Function(String) onSuggestionTap;

  const WelcomeView({super.key, required this.onSuggestionTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!; // 🟢 سحب القاموس

    // 🟢 قائمة الاقتراحات العامة والمترجمة
    final List<Map<String, dynamic>> suggestions = [
      {
        'title': l10n.sugg1Title,
        'subtitle': l10n.sugg1Sub,
        'icon': Icons.email_outlined,
      },
      {
        'title': l10n.sugg2Title,
        'subtitle': l10n.sugg2Sub,
        'icon': Icons.restaurant_menu_rounded,
      },
      {
        'title': l10n.sugg3Title,
        'subtitle': l10n.sugg3Sub,
        'icon': Icons.menu_book_rounded,
      },
      {
        'title': l10n.sugg4Title,
        'subtitle': l10n.sugg4Sub,
        'icon': Icons.flight_takeoff_rounded,
      },
    ];

    return AnimationLimiter(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 600),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(child: widget),
              ),
              children: [
                // 1. الأيقونة الزجاجية
                ScaleAnimation(
                  scale: 0.5,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(isDark ? 0.05 : 0.08),
                      shape: BoxShape.circle,
                      boxShadow: [
                        if (!isDark)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/app_icon.png', 
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // 2. النص الترحيبي (من القاموس)
                Text(
                  l10n.welcomeTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // 3. وصف خفيف (من القاموس)
                Text(
                  l10n.welcomeSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // 4. عنوان قسم الاقتراحات (من القاموس)
                Text(
                  l10n.suggestionsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 20),

                // 5. شبكة الاقتراحات 
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 12, // قللنا المسافات شوية عشان الشاشات الصغيرة
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0, // 🟢 خليناها 1.0 (مربعة) بدل 1.3 عشان ندي مساحة للنص وميضربش Overflow
                  ),
                  itemCount: suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      columnCount: 2,
                      child: ScaleAnimation(
                        scale: 0.8,
                        child: FadeInAnimation(
                          child: InkWell(
                            // لما اليوزر يدوس، هنبعت العنوان والتفاصيل مع بعض للشات
                            onTap: () => onSuggestionTap("${suggestion['title']}: ${suggestion['subtitle']}"),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.surfaceDark : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                  width: 0.5,
                                ),
                                boxShadow: [
                                  if (!isDark) 
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              // 🟢 شيلنا الـ Spacer عشان ميعملش Overflow واعتمدنا على MainAxisAlignment
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center, 
                                children: [
                                  Icon(suggestion['icon'], color: AppColors.primary, size: 26),
                                  const SizedBox(height: 16),
                                  Text(
                                    suggestion['title'],
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    suggestion['subtitle'],
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                    maxLines: 2, // 🟢 سمحنا بسطرين للوصف تحسباً لأي شاشة صغيرة
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}