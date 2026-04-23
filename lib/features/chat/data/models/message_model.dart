import 'package:hive/hive.dart';
import '../../domain/entities/message_entity.dart'; 

part 'message_model.g.dart'; 

@HiveType(typeId: 0)
class MessageModel extends HiveObject implements MessageEntity {
  @HiveField(0)
  @override 
  final String text;

  @HiveField(1)
  @override 
  final bool isUser;

  @HiveField(2)
  @override 
  final DateTime createdAt;

  // 🟢 تسجيل حقول الصور الجديدة في Hive
  @HiveField(3)
  @override
  final String? imageUrl;

  @HiveField(4)
  @override
  final String? localImagePath;

  MessageModel({
    required this.text,
    required this.isUser,
    required this.createdAt,
    this.imageUrl,
    this.localImagePath,
  });

  @override
  List<Object?> get props => [text, isUser, createdAt, imageUrl, localImagePath];

  @override
  bool? get stringify => true;
}