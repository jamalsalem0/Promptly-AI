import 'package:equatable/equatable.dart';

class MessageEntity extends Equatable {
  final String text;
  final bool isUser; 
  final DateTime createdAt;
  
  // 🟢 الحقول الجديدة الخاصة بالصور (اختيارية عشان مش كل الرسائل فيها صور)
  final String? imageUrl; // رابط الصورة الجاية من الذكاء الاصطناعي
  final String? localImagePath; // مسار الصورة اللي المستخدم اختارها من جهازه

  const MessageEntity({
    required this.text,
    required this.isUser,
    required this.createdAt,
    this.imageUrl,
    this.localImagePath,
  });

  @override
  List<Object?> get props => [text, isUser, createdAt, imageUrl, localImagePath];
}