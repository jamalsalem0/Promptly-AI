import 'package:equatable/equatable.dart';

// ده الخطأ اللي هيروح لطبقة الـ Presentation عشان يظهر للمستخدم
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}