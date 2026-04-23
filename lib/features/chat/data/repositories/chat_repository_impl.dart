import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';
import '../../../../core/errors/failures.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/message_model.dart';
import '../models/chat_session_model.dart'; 
import '../../domain/repositories/chat_repository.dart';
import '../../domain/entities/message_entity.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  
  // 🟢 1. شيلنا الـ Box الثابت، وخليناه متغير (عشان نفتحه ونقفله بمزاجنا)
  Box<ChatSessionModel>? _sessionBox;

  ChatRepositoryImpl({required this.remoteDataSource});

  // 🟢 2. دالة فتح صندوق اليوزر (بتتنده من الـ Cubit وقت تسجيل الدخول)
  @override
  Future<void> initUserBox(String userId) async {
    // لو فيه صندوق مفتوح بالغلط، نقفله الأول
    if (_sessionBox != null && _sessionBox!.isOpen) {
      await _sessionBox!.close();
    }
    // نفتح صندوق جديد مخصص لليوزر ده بس!
    _sessionBox = await Hive.openBox<ChatSessionModel>('chat_sessions_$userId');
  }

  // 🟢 3. دالة قفل صندوق اليوزر (بتتنده وقت تسجيل الخروج)
  @override
  Future<void> closeUserBox() async {
    if (_sessionBox != null && _sessionBox!.isOpen) {
      await _sessionBox!.close();
      _sessionBox = null; // بنصفر المتغير
    }
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage(String message) async {
    try {
      final remoteMessage = await remoteDataSource.getChatCompletion(message);
      return Right(remoteMessage);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  List<MessageEntity> getChatHistory() {
    // 🟢 نتأكد إن الصندوق مفتوح الأول
    if (_sessionBox == null || _sessionBox!.isEmpty) return [];
    return _sessionBox!.values.last.messages.cast<MessageEntity>().toList();
  }

  @override
  Future<List<ChatSession>> getAllSessions() async {
    // 🟢 لو الصندوق لسه متفتحش (اليوزر معملش لوجين)، نرجع لستة فاضية
    if (_sessionBox == null || !_sessionBox!.isOpen) return [];
    return _sessionBox!.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> saveSession(ChatSession session) async {
    // 🟢 مستحيل يحفظ حاجة لو الصندوق مقفول
    if (_sessionBox == null || !_sessionBox!.isOpen) return;
    final model = ChatSessionModel.fromEntity(session);
    await _sessionBox!.put(model.id, model);
  }
}