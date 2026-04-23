import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// 🟢 استدعاء قاموس الترجمة

// استدعاءات الويدجتس المنفصلة
import 'package:promptly/core/utils/drawer_logout_button.dart';
import 'package:promptly/core/utils/drawer_user_header.dart';
import 'package:promptly/core/utils/language_toggle_button.dart';
import 'package:promptly/core/utils/drawer_chat_history.dart'; 
import 'package:promptly/core/widgets/custom_theme_button.dart'; 

// استدعاءات الكيوبيت والثيم
import 'package:promptly/features/chat/presentation/state/auth_cubit.dart';
import 'package:promptly/features/chat/presentation/state/auth_state.dart';
import 'package:promptly/features/chat/presentation/state/chat_cubit.dart';
import 'package:promptly/l10n/app_localizations.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/app_colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    
    // 🟢 سحب القاموس عشان نستخدمه في الشاشة
    final l10n = AppLocalizations.of(context)!; 

    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          String userName = '';
          String userEmail = '';
          
          if (state is AuthAuthenticated) {
            userName = state.user.name;
            userEmail = state.user.email;
          }

          return Column(
            children: [
              // الهيدر ثابت فوق
              DrawerUserHeader(userName: userName, userEmail: userEmail),
              const SizedBox(height: 10),

              // 🟢 استخدام القاموس بدل النصوص الثابتة
              _buildDrawerItem(
                icon: Icons.add_circle_outline_rounded, 
                title: l10n.newChat, // 🟢 هنا استخدمنا 'محادثة جديدة' من القاموس
                onTap: () {
                  context.read<ChatCubit>().startNewChat();
                  Navigator.pop(context);
                },
                theme: theme,
                isDark: isDark,
              ),

              _buildDrawerItem(
                icon: Icons.settings_outlined,
                title: l10n.settings, // 🟢 هنا استخدمنا 'الإعدادات' من القاموس
                onTap: () {},
                theme: theme,
                isDark: isDark,
              ),

              const SizedBox(height: 10),
              Divider(color: theme.dividerColor, thickness: 0.5, height: 1),
              const SizedBox(height: 10),

              // مساحة السجل الديناميكية
              const Expanded(child: DrawerChatHistory()),

              // قسم التفضيلات والخروج
              Divider(color: theme.dividerColor, thickness: 0.5, height: 1), 
              const SizedBox(height: 16),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    LanguageToggleButton(), 
                    CustomThemeButton(),    
                  ],
                ),
              ),

              const SizedBox(height: 16),
              const DrawerLogoutButton(),
              const SizedBox(height: 24), 
            ],
          );
        },
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        size: 22,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}