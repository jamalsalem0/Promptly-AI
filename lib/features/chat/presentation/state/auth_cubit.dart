import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart'; // 🟢 السطر اللي كان ناقص
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final FirebaseAuth firebaseAuth;

  AuthCubit({
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.firebaseAuth,
  }) : super(AuthInitial()) {
    _checkCurrentAuth(); // 🟢 أول ما يشتغل يشوف لو اليوزر مسجل دخول قبل كده
  }

void _checkCurrentAuth() {
    final currentUser = firebaseAuth.currentUser;
    if (currentUser != null) {
      // 🟢 التعديل هنا: بنطلب الاسم الحقيقي من فايربيز (displayName)
      emit(AuthAuthenticated(
        UserEntity(
          uid: currentUser.uid, 
          email: currentUser.email ?? '', 
          name: currentUser.displayName ?? 'مستخدم ذكي', // لو مفيش اسم يعرض ده
        )
      ));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    final result = await loginUseCase(email, password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> signUp(String name, String email, String password) async {
    emit(AuthLoading());
    final result = await signUpUseCase(name, email, password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> logout() async {
    await firebaseAuth.signOut();
    emit(AuthUnauthenticated());
  }
}