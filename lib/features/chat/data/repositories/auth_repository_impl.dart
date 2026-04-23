import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserEntity>> loginWithEmail(String email, String password) async {
    try {
      final user = await remoteDataSource.loginWithEmail(email, password);
      return Right(user);
    } on FirebaseAuthException catch (e) {
      // 🟢 تمرير كود الخطأ لدالة الترجمة
      return Left(ServerFailure(_mapFirebaseAuthErrorToArabic(e.code)));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ غير متوقع، يرجى المحاولة لاحقاً.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail(String name, String email, String password) async {
    try {
      final user = await remoteDataSource.signUpWithEmail(name, email, password);
      return Right(user);
    } on FirebaseAuthException catch (e) {
      // 🟢 تمرير كود الخطأ لدالة الترجمة
      return Left(ServerFailure(_mapFirebaseAuthErrorToArabic(e.code)));
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء إنشاء الحساب، يرجى المحاولة لاحقاً.'));
    }
  }

  // 🟢 دالة سحرية لترجمة أشهر أخطاء فايربيز لرسائل مستخدم شيك
  String _mapFirebaseAuthErrorToArabic(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً. يرجى اختيار كلمة مرور أقوى.';
      case 'email-already-in-use':
        return 'هذا البريد مسجل بالفعل! قم بتسجيل الدخول بدلاً من ذلك.';
      case 'user-not-found':
        return 'لم نجد حساباً بهذا البريد. تأكد منه أو أنشئ حساباً جديداً.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'كلمة المرور أو البريد الإلكتروني غير صحيح. حاول مرة أخرى.';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'network-request-failed':
        return 'لا يوجد اتصال بالإنترنت. تأكد من الشبكة وحاول مجدداً 🌐';
      case 'too-many-requests':
        return 'محاولات كثيرة خاطئة. يرجى المحاولة لاحقاً.';
      default:
        return 'حدث خطأ في المصادقة. يرجى المحاولة مرة أخرى.';
    }
  }
}