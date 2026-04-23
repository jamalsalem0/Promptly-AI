import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid, 
    required super.email, 
    required super.name,
  });

  // دالة ذكية بتحول مستخدم فايربيز للموديل بتاعنا
  factory UserModel.fromFirebaseUser(User user, String name) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      name: name,
    );
  }
}