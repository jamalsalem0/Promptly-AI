import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart'; 
import 'package:firebase_core/firebase_core.dart'; 

// 🟢 1. استدعاءات مكتبات الترجمة
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:promptly/l10n/app_localizations.dart';
import 'package:promptly/features/chat/presentation/pages/auth_screen.dart';
import 'package:promptly/features/chat/presentation/state/auth_cubit.dart';
import 'package:promptly/features/chat/presentation/state/auth_state.dart';
import 'firebase_options.dart'; 

import 'package:promptly/features/chat/data/models/message_model.dart'; 
import 'package:promptly/features/chat/data/models/chat_session_model.dart'; 
import 'package:promptly/features/chat/presentation/pages/chat_screen.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/locale_cubit.dart'; // 🟢 2. استدعاء العقل المدبر للغة
import 'features/chat/presentation/state/chat_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تشغيل Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // تهيئة Hive وتسجيل الـ Adapters
  await Hive.initFlutter();
  Hive.registerAdapter(MessageModelAdapter());     
  Hive.registerAdapter(ChatSessionModelAdapter()); 

  // فتح صناديق البيانات
  await Hive.openBox<MessageModel>('chat_history');
  await Hive.openBox<ChatSessionModel>('chat_sessions'); 

  // تهيئة حقن الاعتماديات (DI)
  await initServiceLocator();
  
  runApp(const PromptlyApp());
}

class PromptlyApp extends StatelessWidget {
  const PromptlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ChatCubit>()),
        BlocProvider(create: (_) => sl<AuthCubit>()), 
        BlocProvider(create: (_) => ThemeCubit()), 
        BlocProvider(create: (_) => LocaleCubit()), // 🟢 3. حقن الكيوبيت بتاع اللغة
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          // 🟢 4. غلفنا التطبيق بـ BlocBuilder عشان يسمع لتغيير اللغة فورا
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp(
                title: 'Promptly AI',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode, 
                
                // 🟢 5. إعدادات الترجمة الرسمية
                locale: locale, // اللغة الحالية اللي الكيوبيت باعتها
                localizationsDelegates: const [
                  AppLocalizations.delegate, // ده القاموس بتاعنا اللي اتولد
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('ar'), // العربي
                  Locale('en'), // الإنجليزي
                ],

                home: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    if (state is AuthAuthenticated) {
                      return const ChatScreen(); 
                    }
                    return const AuthScreen(); 
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}