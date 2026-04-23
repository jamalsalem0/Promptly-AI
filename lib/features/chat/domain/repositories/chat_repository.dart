import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/message_entity.dart';

// 🟢 موديل سريع يمثل "الجلسة" الواحدة (زي محادثة "تعلم بايثون" مثلاً)
class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final List<MessageEntity> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.messages,
  });
}

abstract class ChatRepository {
  Future<Either<Failure, MessageEntity>> sendMessage(String message);
  
  // 🟢 (دالة قديمة) بنجيب بيها رسايل المحادثة الحالية (هتتغير قدام)
  List<MessageEntity> getChatHistory(); 

  // 🟢 (دوال جديدة) للتجهيز لسجل المحادثات
  // 1. تجيب كل المحادثات عشان نعرضهم في الـ Drawer
  Future<List<ChatSession>> getAllSessions();
  
  // 2. تحفظ محادثة معينة في السجل
  Future<void> saveSession(ChatSession session);
  Future<void> initUserBox(String userId);
  Future<void> closeUserBox();
}