import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  // 🟢 البداية الافتراضية نخليها دارك عشان ده الـ Vibe بتاع الذكاء الاصطناعي
  ThemeCubit() : super(ThemeMode.dark);

  void toggleTheme(bool isDark) {
    // 🟢 التعديل هنا: لو هو دارك خليه لايت، ولو مش دارك خليه دارك
    emit(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}