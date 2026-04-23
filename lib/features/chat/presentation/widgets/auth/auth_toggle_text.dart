import 'package:flutter/material.dart';
import 'package:promptly/core/theme/app_colors.dart';
import 'package:promptly/l10n/app_localizations.dart';

class AuthToggleText extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onToggle;

  const AuthToggleText({
    super.key,
    required this.isLogin,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!; // 🟢 السحب
    
    return TextButton(
      onPressed: onToggle,
      style: TextButton.styleFrom(
        overlayColor: AppColors.primary.withOpacity(0.1),
      ),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodyMedium,
          children: [
            TextSpan(text: isLogin ? l10n.dontHaveAccount : l10n.alreadyHaveAccount), // 🟢 الترجمة
            TextSpan(
              text: isLogin ? l10n.createNewAccount : l10n.login, // 🟢 الترجمة
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}