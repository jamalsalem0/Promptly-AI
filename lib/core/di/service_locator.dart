import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 🟢 استدعاء فايربيز
import 'package:cloud_firestore/cloud_firestore.dart'; // 🟢 استدعاء قاعدة البيانات
import 'package:promptly/features/chat/data/datasources/auth_remote_data_source.dart';
import 'package:promptly/features/chat/data/repositories/auth_repository_impl.dart';
import 'package:promptly/features/chat/domain/repositories/auth_repository.dart';
import 'package:promptly/features/chat/domain/usecases/login_usecase.dart';
import 'package:promptly/features/chat/domain/usecases/sign_up_usecase.dart';
import 'package:promptly/features/chat/presentation/state/auth_cubit.dart';

// --- استدعاءات الشات ---
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/send_message_usecase.dart';
import '../../features/chat/presentation/state/chat_cubit.dart';

// --- استدعاءات المصادقة (Auth) الجديدة 🟢 ---

import '../network/dio_consumer.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // ---------------------------------------------------
  // 0. External (Firebase) 🟢
  // ---------------------------------------------------
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // ---------------------------------------------------
  // 1. Core
  // ---------------------------------------------------
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<DioConsumer>(() => DioConsumer(dio: sl()));

  // ---------------------------------------------------
  // 2. Data Sources
  // ---------------------------------------------------
  // شات
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(),
  );
  // مصادقة 🟢
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), firestore: sl()),
  );

  // ---------------------------------------------------
  // 3. Repositories
  // ---------------------------------------------------
  // شات
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: sl()),
  );
  // مصادقة 🟢
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // ---------------------------------------------------
  // 4. Use Cases
  // ---------------------------------------------------
  // شات
  sl.registerLazySingleton<SendMessageUseCase>(
    () => SendMessageUseCase(sl()),
  );
  // مصادقة 🟢
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));

  // ---------------------------------------------------
  // 5. State Management (Cubits)
  // ---------------------------------------------------
  // شات
  sl.registerFactory<ChatCubit>(
    () => ChatCubit(
      sendMessageUseCase: sl(),
      chatRepository: sl(), 
    ),
  );
  // مصادقة 🟢
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(
      loginUseCase: sl(),
      signUpUseCase: sl(),
      firebaseAuth: sl(),
    ),
  );
}