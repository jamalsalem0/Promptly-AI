import 'dart:io';
import 'package:flutter/material.dart';
import 'package:promptly/l10n/app_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vibration/vibration.dart';
import 'package:image_picker/image_picker.dart';
// 🟢 1. استدعاء قاموس الترجمة
import '../../../../core/theme/app_colors.dart';

class SmartChatInput extends StatefulWidget {
  final Function(String text, String? imagePath) onSend;

  const SmartChatInput({super.key, required this.onSend});

  @override
  State<SmartChatInput> createState() => _SmartChatInputState();
}

class _SmartChatInputState extends State<SmartChatInput> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isListening = false;
  bool _hasText = false;
  String? _selectedImagePath;
  
  bool _isSpeechInitialized = false; 

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _hasText = _controller.text.trim().isNotEmpty;
      });
    });
  }

  Future<void> _initSpeechIfNeeded() async {
    if (!_isSpeechInitialized) {
      try {
        _isSpeechInitialized = await _speechToText.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              if (mounted) setState(() => _isListening = false);
            }
          },
          onError: (error) {
            if (mounted) setState(() => _isListening = false);
          },
        );
      } catch (e) {
        debugPrint("Speech init error: $e"); 
      }
    }
  }

  void _startListening() async {
    var status = await Permission.microphone.request();
    
    if (status.isGranted) {
      await _initSpeechIfNeeded();

      if (_isSpeechInitialized) {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 50, amplitude: 100);
        }
        
        // 🟢 تريكة المايك الذكي: بنشوف لغة التطبيق الحالية إيه ونخلي المايك يسمع على أساسها
        final currentLanguage = Localizations.localeOf(context).languageCode;
        final speechLocale = currentLanguage == 'ar' ? 'ar_SA' : 'en_US';

        await _speechToText.listen(
          onResult: (result) {
            if (mounted) {
              setState(() {
                _controller.text = result.recognizedWords;
              });
            }
          },
          localeId: speechLocale, // 🟢 استخدمنا اللغة المتغيرة هنا
        );
        if (mounted) setState(() => _isListening = true);
      }
    } else {
      _showErrorSnackBar('برجاء تفعيل صلاحية الميكروفون للتحدث مع الذكاء الاصطناعي');
    }
  }

  void _stopListening() async {
    await _speechToText.stop();
    if (mounted) setState(() => _isListening = false);
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      // 🟢 استخدمنا كلمة "حدث خطأ ما" من القاموس
      _showErrorSnackBar(AppLocalizations.of(context)!.errorOccurred);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty || _selectedImagePath != null) {
      widget.onSend(text, _selectedImagePath);
      _controller.clear();
      setState(() {
        _selectedImagePath = null; 
      });
      if (_isListening) _stopListening();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // 🟢 2. سحب القاموس
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24, top: 12),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedImagePath != null)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(File(_selectedImagePath!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  right: -8,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedImagePath = null),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 5,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  decoration: InputDecoration(
                    // 🟢 3. استخدام الترجمة هنا
                    hintText: _isListening ? l10n.listening : l10n.typeYourMessage,
                    hintStyle: TextStyle(
                      color: _isListening
                          ? AppColors.primary
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                    fillColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _pickImage,
                icon: Icon(
                  Icons.image_outlined,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
                padding: EdgeInsets.zero, 
                constraints: const BoxConstraints(), 
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: (_hasText || _selectedImagePath != null)
                    ? _handleSend
                    : (_isListening ? _stopListening : _startListening),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: (_hasText || _selectedImagePath != null)
                        ? AppColors.primary 
                        : (_isListening
                            ? AppColors.error
                            : AppColors.surfaceDark.withOpacity(isDark ? 1 : 0.05)),
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (_isListening || _hasText || _selectedImagePath != null)
                        BoxShadow(
                          color: ((_hasText || _selectedImagePath != null) ? AppColors.primary : AppColors.error).withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: Icon(
                    (_hasText || _selectedImagePath != null)
                        ? Icons.send_rounded
                        : (_isListening ? Icons.mic_rounded : Icons.mic_none_rounded),
                    color: (_hasText || _isListening || _selectedImagePath != null)
                        ? Colors.white
                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}