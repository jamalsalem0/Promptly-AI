import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class LocaleCubit extends Cubit<Locale> {
  // بنبدأ باللغة العربية كلغة افتراضية
  LocaleCubit() : super(const Locale('ar')) {
    _loadSavedLocale();
  }

  static const String _boxName = 'settings_box';
  static const String _localeKey = 'language_code';

  // 🟢 تحميل اللغة المحفوظة أول ما التطبيق يفتح
  Future<void> _loadSavedLocale() async {
    final box = await Hive.openBox(_boxName);
    final savedLanguage = box.get(_localeKey, defaultValue: 'ar');
    emit(Locale(savedLanguage));
  }

  // 🟢 التبديل بين العربي والإنجليزي وحفظ الاختيار
  Future<void> toggleLanguage() async {
    final isArabic = state.languageCode == 'ar';
    final newLocale = isArabic ? const Locale('en') : const Locale('ar');
    
    final box = await Hive.openBox(_boxName);
    await box.put(_localeKey, newLocale.languageCode);
    
    emit(newLocale);
  }
}