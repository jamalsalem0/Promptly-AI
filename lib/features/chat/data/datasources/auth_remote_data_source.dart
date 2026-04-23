import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> loginWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String name, String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({required this.firebaseAuth, required this.firestore});

  @override
  Future<UserModel> loginWithEmail(String email, String password) async {
    final userCredential = await firebaseAuth.signInWithEmailAndPassword(
      email: email, 
      password: password,
    );
    
    // جلب اسم المستخدم من قاعدة البيانات
    final doc = await firestore.collection('users').doc(userCredential.user!.uid).get();
    
    // 🟢 أمان أكتر: لو الاسم مش في Firestore، هنجيبه من بيانات Auth الأساسية
    final name = doc.data()?['name'] ?? userCredential.user?.displayName ?? 'مستخدم ذكي';

    return UserModel.fromFirebaseUser(userCredential.user!, name);
  }

  @override
  Future<UserModel> signUpWithEmail(String name, String email, String password) async {
    final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email, 
      password: password,
    );
    
    // 🟢 السطر السحري: ده اللي بيحفظ الاسم جوه FirebaseAuth نفسه
    // عشان لما التطبيق يعمل Restart، يلاقي الاسم فوراً من غير ما نقرأ من Database
    await userCredential.user?.updateDisplayName(name);
    
    // حفظ بيانات المستخدم الجديد في Firestore
    await firestore.collection('users').doc(userCredential.user!.uid).set({
      'uid': userCredential.user!.uid,
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return UserModel.fromFirebaseUser(userCredential.user!, name);
  }
}