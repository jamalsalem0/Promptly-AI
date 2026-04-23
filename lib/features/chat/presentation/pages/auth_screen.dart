import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:promptly/core/utils/custom_snackbar.dart';
import 'package:promptly/features/chat/presentation/widgets/auth/auth_toggle_text.dart';
import 'package:promptly/features/chat/presentation/widgets/auth/auth_top_bar.dart';
import 'package:promptly/features/chat/presentation/widgets/auth/custom_auth_field.dart';
import 'package:promptly/features/chat/presentation/widgets/auth/glowing_logo.dart';
import 'package:promptly/features/chat/presentation/widgets/auth/social_login_section.dart';
import 'package:promptly/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../chat/presentation/pages/chat_screen.dart';
import '../state/auth_cubit.dart';
import '../state/auth_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true; 
  
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final l10n = AppLocalizations.of(context)!; // 🟢 سحب القاموس للرسايل

    if (email.isEmpty || password.isEmpty || (!isLogin && name.isEmpty)) {
      CustomSnackBar.show(
        context: context,
        message: l10n.fillRequiredFields, // 🟢 الترجمة
        isError: true,
      );
      return; 
    }

    if (password.length < 6) {
      CustomSnackBar.show(
        context: context,
        message: l10n.passwordLengthError, // 🟢 الترجمة
        isError: true,
      );
      return;
    }

    if (isLogin) {
      context.read<AuthCubit>().login(email, password);
    } else {
      context.read<AuthCubit>().signUp(name, email, password);
    }
  }

  void _toggleLoginMode() {
    setState(() {
      isLogin = !isLogin;
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!; // 🟢 سحب القاموس للواجهة

    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            CustomSnackBar.show(
              context: context,
              message: l10n.loginSuccessMessage, // 🟢 الترجمة
              isError: false,
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const ChatScreen()),
            );
          } else if (state is AuthError) {
            CustomSnackBar.show(
              context: context,
              message: state.message,
              isError: true,
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthTopBar(),
                  const SizedBox(height: 40),
                  
                  const AppLogo(),
                  const SizedBox(height: 24),
                  
                  Text(
                    "Promptly AI",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isLogin ? l10n.welcomeBackSubtitle : l10n.createAccountSubtitle, // 🟢 الترجمة
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 40),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutQuart,
                    child: Column(
                      children: [
                        if (!isLogin) ...[
                          CustomAuthField(
                            controller: _nameController,
                            hint: l10n.fullName, // 🟢 الترجمة
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 16),
                        ],
                        CustomAuthField(
                          controller: _emailController,
                          hint: l10n.email, // 🟢 الترجمة
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                        CustomAuthField(
                          controller: _passwordController,
                          hint: l10n.password, // 🟢 الترجمة
                          icon: Icons.lock_outline_rounded,
                          isPassword: true, 
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: state is AuthLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: AppColors.primary.withOpacity(0.4),
                    ),
                    child: state is AuthLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : Text(
                            isLogin ? l10n.login : l10n.signUp, // 🟢 الترجمة
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                  ),

                  const SizedBox(height: 32),
                  const SocialLoginSection(),
                  const SizedBox(height: 32),
                  
                  AuthToggleText(
                    isLogin: isLogin,
                    onToggle: _toggleLoginMode,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}