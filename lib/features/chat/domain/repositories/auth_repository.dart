import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> loginWithEmail(String email, String password);
  Future<Either<Failure, UserEntity>> signUpWithEmail(String name, String email, String password);
  // هنضيف جوجل وفيسبوك هنا بعدين عشان نمشي خطوة خطوة
}