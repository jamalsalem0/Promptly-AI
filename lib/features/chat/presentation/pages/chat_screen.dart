import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:promptly/features/chat/presentation/state/auth_cubit.dart';
import 'package:promptly/features/chat/presentation/state/auth_state.dart';
import 'package:promptly/l10n/app_localizations.dart';
// 🟢 استدعاء قاموس الترجمة
import '../state/chat_cubit.dart';
import '../state/chat_state.dart';
import '../widgets/message_bubble.dart';
import '../widgets/smart_chat_input.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/app_drawer.dart';
import '../widgets/welcome_view.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

@override
  void initState() {
    super.initState();
    
    // 🟢 السطر السحري: نجيب الـ ID بتاع اليوزر اللي فاتح الشاشة، ونفتح الصندوق بتاعه!
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<ChatCubit>().initUserSession(authState.user.uid);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpToBottom();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutQuart, 
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 🟢 سحب القاموس
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      drawer: const AppDrawer(),
      // 🟢 استخدام الترجمة في الـ AppBar
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                  child: state.messages.isEmpty && !state.isLoading
                      ? WelcomeView(
                          key: const ValueKey('WelcomeView'),
                          onSuggestionTap: (text) {
                            context.read<ChatCubit>().sendMessage(text);
                            _scrollToBottom();
                          },
                        )
                      : ListView.builder(
                          key: const ValueKey('ChatList'),
                          controller: _scrollController,
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount:
                              state.messages.length + (state.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == state.messages.length) {
                              return const TypingIndicator();
                            }
                            return MessageBubble(
                              message: state.messages[index],
                            );
                          },
                        ),
                );
              },
            ),
          ),
          SmartChatInput(
            onSend: (text, imagePath) {
              context.read<ChatCubit>().sendMessage(text);
              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }
}