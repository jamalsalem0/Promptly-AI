import 'package:equatable/equatable.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart'; // 🟢 استدعينا الـ ChatSession من هنا

class ChatState extends Equatable {
  final List<MessageEntity> messages;
  final bool isLoading;
  final String? errorMessage; 
  
  // 🟢 الإضافات الجديدة للسجل (History)
  final String? currentSessionId; 
  final List<ChatSession> allSessions; 

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.errorMessage,
    this.currentSessionId,
    this.allSessions = const [], // في البداية القائمة فاضية
  });

  ChatState copyWith({
    List<MessageEntity>? messages,
    bool? isLoading,
    String? errorMessage,
    String? currentSessionId,
    List<ChatSession>? allSessions,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, 
      currentSessionId: currentSessionId ?? this.currentSessionId,
      allSessions: allSessions ?? this.allSessions,
    );
  }

  @override
  List<Object?> get props => [messages, isLoading, errorMessage, currentSessionId, allSessions];
}