import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:promptly/features/chat/presentation/pages/auth_screen.dart';
import 'package:promptly/features/chat/presentation/state/auth_cubit.dart';
// 🟢 1. استدعاء الـ ChatCubit
import 'package:promptly/features/chat/presentation/state/chat_cubit.dart';
import 'package:promptly/l10n/app_localizations.dart'; 
// 🟢 تم تصحيح مسار القاموس للمسار الرسمي بتاع فلاتر

class DrawerLogoutButton extends StatelessWidget {
  const DrawerLogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!; 

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
      ),
      title: Text(
        l10n.logout, 
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : Colors.black87,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () async {
        // 🟢 2. نقفل صندوق المحادثات ونمسح الشاشة الأول (عشان اليوزر اللي بعده ميشوفش حاجة)
        await context.read<ChatCubit>().clearData();
        
        // 🟢 3. نسجل خروج من فايربيز
        await context.read<AuthCubit>().logout();
        
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AuthScreen()),
            (route) => false,
          );
        }
      },
    );
  }
}