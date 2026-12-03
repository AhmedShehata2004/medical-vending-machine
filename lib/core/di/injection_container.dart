import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:my_medical_vending_machine/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/auto_login_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/forgot_pass_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/logout_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_up_use_case.dart';

import '../services/secure_storage_service.dart';

// Auth
import '../../features/auth/data/datasources/auth_remote_data_source.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // External
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Core Services
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), firestore: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases - Auth
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => AutoLoginUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // Cubits / Blocs
  sl.registerFactory(
    () => AuthCubit(
      signInUseCase: sl(),
      signUpUseCase: sl(),
      signInWithGoogleUseCase: sl(),
      autoLoginUseCase: sl(),
      forgotPasswordUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );
}
