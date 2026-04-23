import 'package:google_generative_ai/google_generative_ai.dart' hide ServerException;
import '../../../../core/network/api_constants.dart';
import '../models/message_model.dart';
import '../../../../core/errors/exceptions.dart';

abstract class ChatRemoteDataSource {
  Future<MessageModel> getChatCompletion(String message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  late final GenerativeModel _model;
  late final ChatSession _chatSession; // الذاكرة اللي بتحتفظ بسياق المحادثة

  ChatRemoteDataSourceImpl() {
    // 1. تهيئة الموديل بالاسم والـ Key من ملف الثوابت
    _model = GenerativeModel(
      model: ApiConstants.modelName, 
      apiKey: ApiConstants.apiKey,
    );
    
    // 2. فتح جلسة محادثة جديدة أول ما الكلاس يشتغل
    _chatSession = _model.startChat();
  }

  @override
  Future<MessageModel> getChatCompletion(String message) async {
    try {
      // 3. بنبعت الرسالة جوه الجلسة (عشان يفتكر إحنا بنقول إيه)
      final response = await _chatSession.sendMessage(Content.text(message));
      
      if (response.text == null) {
        throw ServerException(message: "لم يتم استلام رد من الذكاء الاصطناعي.");
      }

      // 4. تحويل الرد لـ Model عشان التطبيق يفهمه
      return MessageModel(
        text: response.text!,
        isUser: false,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      // 🟢 5. طباعة الخطأ الفعلي في الكونسول للمطور (عشان منقعدش نخمن)
      print("❌ الخطأ الفعلي القادم من جوجل: $e");
      
      // رمي الخطأ الفعلي عشان يظهر للمستخدم أو المطور في الشاشة
      throw ServerException(message: "تفاصيل الخطأ: $e");
    }
  }
}