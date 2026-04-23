import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final SendMessageUseCase sendMessageUseCase;
  final ChatRepository chatRepository;

  ChatCubit({
    required this.sendMessageUseCase,
    required this.chatRepository,
  }) : super(const ChatState()); // 🟢 1. شيلنا _loadHistory() من هنا عشان منعرضش داتا قبل ما نعرف اليوزر

  // 🟢 2. دالة جديدة: تهيئة جلسة المستخدم (بتتنده لما اليوزر يعمل Login بنجاح)
  Future<void> initUserSession(String userId) async {
    // بنبلغ الـ Repository يفتح صندوق مخصص لليوزر ده بالـ ID بتاعه
    await chatRepository.initUserBox(userId); 
    _loadHistory();
  }

  // 🟢 3. دالة جديدة: تنظيف البيانات (بتتنده لما اليوزر يعمل Logout)
  Future<void> clearData() async {
    await chatRepository.closeUserBox(); // بنقفل صندوق اليوزر الحالي
    emit(const ChatState()); // بنصفر الـ State بالكامل عشان الشاشة تفضى
  }

  void _loadHistory() async {
    final sessions = await chatRepository.getAllSessions();
    sessions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(state.copyWith(allSessions: sessions));
  }

  void startNewChat() {
    emit(ChatState( 
      messages: const [], 
      isLoading: false,
      errorMessage: null,
      currentSessionId: null, 
      allSessions: state.allSessions, 
    ));
  }

  void loadSession(String sessionId) {
    final session = state.allSessions.firstWhere((s) => s.id == sessionId);
    emit(state.copyWith(
      currentSessionId: session.id,
      messages: session.messages,
      isLoading: false,
      errorMessage: null,
    ));
  }

  void sendMessage(String text) async {
    final userMessage = MessageEntity(
      text: text,
      isUser: true,
      createdAt: DateTime.now(),
    );

    final updatedMessages = List<MessageEntity>.from(state.messages)..add(userMessage);

    String sessionId = state.currentSessionId ?? DateTime.now().millisecondsSinceEpoch.toString();
    String sessionTitle = '';
    
    if (state.currentSessionId == null) {
      final words = text.split(' ');
      sessionTitle = words.take(4).join(' ');
      if (words.length > 4) sessionTitle += '...';
    } else {
      sessionTitle = state.allSessions.firstWhere((s) => s.id == sessionId).title;
    }

    emit(state.copyWith(
      messages: updatedMessages,
      isLoading: true,
      errorMessage: null, 
      currentSessionId: sessionId,
    ));

    _saveCurrentSession(sessionId, sessionTitle, updatedMessages);

    final result = await sendMessageUseCase(text);

    result.fold(
      (failure) {
        emit(state.copyWith(
          isLoading: false, 
          errorMessage: failure.message,
        ));
      },
      (aiMessage) {
        final finalMessages = List<MessageEntity>.from(state.messages)..add(aiMessage);
        emit(state.copyWith(
          messages: finalMessages, 
          isLoading: false,
        ));
        _saveCurrentSession(sessionId, sessionTitle, finalMessages);
      },
    );
  }

  Future<void> _saveCurrentSession(String id, String title, List<MessageEntity> msgs) async {
    final newSession = ChatSession( // تأكد إن الـ Entity أو الـ Model ده متوافق مع تعديلاتك
      id: id,
      title: title,
      createdAt: msgs.first.createdAt,
      messages: msgs,
    );
    
    await chatRepository.saveSession(newSession);
    
    final sessions = await chatRepository.getAllSessions();
    sessions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    emit(state.copyWith(allSessions: sessions));
  }
}