import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:promptly/l10n/app_localizations.dart';
// 🟢 استدعاء قاموس الترجمة
import '../../../../core/theme/app_colors.dart';
import '../../../features/chat/presentation/state/chat_cubit.dart';
import '../../../features/chat/presentation/state/chat_state.dart';

class DrawerChatHistory extends StatelessWidget {
  const DrawerChatHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // 🟢 سحب القاموس عشان نستخدمه في الشاشة
    final l10n = AppLocalizations.of(context)!;

    // بنستمع للكيوبيت عشان نجيب السجل
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final sessions = state.allSessions;

        if (sessions.isEmpty) {
          // لو مفيش محادثات، مش هنعرض حاجة
          return const SizedBox.shrink(); 
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                l10n.chatHistory, // 🟢 هنا استخدمنا الترجمة بدل النص الثابت
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            // الليستة جوه Expanded عشان تاخد المساحة الباقية وتعمل Scroll براحتها
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  // بنشوف لو المحادثة دي هي اللي فاتحينها دلوقتي عشان نلونها
                  final isActive = session.id == state.currentSessionId;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: isActive 
                            ? AppColors.primary 
                            : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      ),
                      title: Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                          color: isActive 
                              ? AppColors.primary 
                              : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                        ),
                      ),
                      // تأثير الـ Hover والاختيار
                      selected: isActive,
                      selectedTileColor: AppColors.primary.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onTap: () {
                        // 1. نلود المحادثة دي
                        context.read<ChatCubit>().loadSession(session.id);
                        // 2. نقفل الدرج
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}