// ده الخطأ اللي بيحصل في طبقة الـ Data
class ServerException implements Exception {
  final String message;
  
  ServerException({required this.message});
}