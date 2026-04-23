import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:gal/gal.dart';
import 'package:promptly/l10n/app_localizations.dart'; 
// 🟢 1. استدعاء قاموس الترجمة
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/custom_snackbar.dart'; 
import '../../domain/entities/message_entity.dart';

class MessageBubble extends StatelessWidget {
  final MessageEntity message;

  const MessageBubble({
    super.key,
    required this.message,
  });

  Future<void> _saveImage(BuildContext context, String url) async {
    try {
      final ByteData imageData = await NetworkAssetBundle(Uri.parse(url)).load("");
      final Uint8List bytes = imageData.buffer.asUint8List();
      
      await Gal.putImageBytes(bytes);
      
      if (context.mounted) {
        // 🟢 استخدام الترجمة في رسالة النجاح
        CustomSnackBar.show(
          context: context,
          message: AppLocalizations.of(context)!.imageSaveSuccess,
          isError: false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        // 🟢 استخدام الترجمة في رسالة الخطأ
        CustomSnackBar.show(
          context: context, 
          message: AppLocalizations.of(context)!.errorOccurred, 
          isError: true
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // 🟢 2. سحب القاموس
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : theme.colorScheme.surface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 0),
                bottomRight: Radius.circular(isUser ? 0 : 16),
              ),
              boxShadow: isUser
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      )
                    ],
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isUser && message.localImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(message.localImagePath!), fit: BoxFit.cover),
                    ),
                  ),

                if (!isUser && message.imageUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        message.imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                      ),
                    ),
                  ),

                if (message.text.isNotEmpty)
                  isUser
                      ? Text(
                          message.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textPrimaryDark, 
                          ),
                        )
                      : MarkdownBody(
                          data: message.text,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet(
                            p: theme.textTheme.bodyLarge,
                            code: theme.textTheme.bodyMedium?.copyWith(
                              backgroundColor: isDark ? Colors.black26 : Colors.grey.shade200,
                              color: isDark ? Colors.amber.shade200 : Colors.red.shade800,
                              fontFamily: 'monospace',
                            ),
                            codeblockDecoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E2C) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                            ),
                            codeblockPadding: const EdgeInsets.all(12),
                          ),
                        ),
              ],
            ),
          ),
          
          if (!isUser)
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.text.isNotEmpty)
                    _buildActionButton(
                      icon: Icons.copy_rounded,
                      label: l10n.copyButton, // 🟢 الترجمة هنا
                      isDark: isDark,
                      theme: theme,
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: message.text));
                        if (context.mounted) {
                          CustomSnackBar.show(
                            context: context, 
                            message: l10n.copySuccess, // 🟢 الترجمة هنا
                            isError: false
                          );
                        }
                      },
                    ),
                  
                  if (message.text.isNotEmpty && message.imageUrl != null)
                    const SizedBox(width: 16), 
                  
                  if (message.imageUrl != null)
                    _buildActionButton(
                      icon: Icons.download_rounded,
                      label: l10n.saveImageButton, // 🟢 الترجمة هنا
                      isDark: isDark,
                      theme: theme,
                      onTap: () => _saveImage(context, message.imageUrl!),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon, 
    required String label, 
    required bool isDark, 
    required ThemeData theme, 
    required VoidCallback onTap
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: isDark ? Colors.white54 : Colors.black54),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}