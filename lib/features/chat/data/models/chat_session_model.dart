import 'package:hive/hive.dart';
import '../../domain/repositories/chat_repository.dart'; // المكان اللي عرفنا فيه ChatSession
import 'message_model.dart';

part 'chat_session_model.g.dart'; // 🟢 ضروري عشان الـ Build Runner

@HiveType(typeId: 1)
class ChatSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  final List<MessageModel> messages;

  ChatSessionModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.messages,
  });

  // 🟢 تحويل من Entity (بتاع الـ Domain) لـ Model (عشان يتحفظ في Hive)
  factory ChatSessionModel.fromEntity(ChatSession session) {
    return ChatSessionModel(
      id: session.id,
      title: session.title,
      createdAt: session.createdAt,
      // بنحول كل MessageEntity لـ MessageModel
      messages: session.messages.map((msg) => MessageModel(
        text: msg.text,
        isUser: msg.isUser,
        createdAt: msg.createdAt,
      )).toList(),
    );
  }

  // 🟢 تحويل من Model لـ Entity (عشان نعرضه في الـ UI)
  ChatSession toEntity() {
    return ChatSession(
      id: id,
      title: title,
      createdAt: createdAt,
      // MessageModel بيورث من MessageEntity فممكن نمرره بسهولة
      messages: messages.cast(), 
    );
  }
}