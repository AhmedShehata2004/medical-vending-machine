import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import 'package:my_medical_vending_machine/features/user/data/datasource/user_remote_data_source.dart';

// Core Services
import '../services/cloudinary_image_upload_service.dart';
import '../services/image_upload_service.dart';
import '../services/secure_storage_service.dart';

// Auth
import 'package:my_medical_vending_machine/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:my_medical_vending_machine/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/auto_login_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/forgot_pass_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/logout_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:my_medical_vending_machine/features/auth/presentation/cubit/auth_cubit.dart';

// Admin
import '../../features/admin/data/datasources/admin_remote_data_source.dart';
import '../../features/admin/data/repositories/admin_inventory_repository_impl.dart';
import '../../features/admin/data/repositories/admin_machine_repository_impl.dart';
import '../../features/admin/data/repositories/admin_medicine_repository_impl.dart';
import '../../features/admin/data/repositories/admin_order_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_inventory_repository.dart';
import '../../features/admin/domain/repositories/admin_machine_repository.dart';
import '../../features/admin/domain/repositories/admin_medicine_repository.dart';
import '../../features/admin/domain/repositories/admin_order_repository.dart';
import '../../features/admin/domain/usecases/admin_inventory_usecases.dart';
import '../../features/admin/domain/usecases/admin_machine_usecases.dart';
import '../../features/admin/domain/usecases/admin_medicine_usecases.dart';
import '../../features/admin/domain/usecases/admin_order_usecases.dart';
import '../../features/admin/presentation/cubit/admin_inventory_cubit.dart';
import '../../features/admin/presentation/cubit/admin_machines_cubit.dart';
import '../../features/admin/presentation/cubit/admin_medicine_catalog_cubit.dart';
import '../../features/admin/presentation/cubit/admin_orders_cubit.dart';

import '../services/location_service.dart';
import '../../features/user/data/repositories/user_checkout_repository_impl.dart';
import '../../features/user/data/repositories/user_profile_repository_impl.dart';
import '../../features/user/data/repositories/user_store_repository_impl.dart';
import '../../features/user/domain/repositories/user_checkout_repository.dart';
import '../../features/user/domain/repositories/user_profile_repository.dart';
import '../../features/user/domain/repositories/user_store_repository.dart';
import '../../features/user/presentation/cubit/user_cart_cubit.dart';
import '../../features/user/presentation/cubit/user_orders_cubit.dart';
import '../../features/user/presentation/cubit/user_store_cubit.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // External
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Core Services
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  sl.registerLazySingleton<ImageUploadService>(
    () => CloudinaryImageUploadService(
      cloudName: 't0p106ls',
      uploadPreset: 'medicines-unsigned',
    ),
  );
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<AdminRemoteDataSource>(
    () => AdminRemoteDataSourceImpl(firestore: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AdminMachineRepository>(
    () => AdminMachineRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AdminMedicineRepository>(
    () => AdminMedicineRepositoryImpl(
      remoteDataSource: sl(),
      imageUploadService: sl(),
    ),
  );
  sl.registerLazySingleton<AdminInventoryRepository>(
    () => AdminInventoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AdminOrderRepository>(
    () => AdminOrderRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases - Auth
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl()));
  sl.registerLazySingleton(() => AutoLoginUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // Use Cases - Admin Machines
  sl.registerLazySingleton(() => GetAdminMachinesUseCase(sl()));
  sl.registerLazySingleton(() => GetMachineByIdUseCase(sl()));
  sl.registerLazySingleton(() => CreateMachineUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMachineUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMachineStatusUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMachineUseCase(sl()));

  // Use Cases - Admin Medicines
  sl.registerLazySingleton(() => GetCentralMedicinesUseCase(sl()));
  sl.registerLazySingleton(() => UploadMedicineImageUseCase(sl()));
  sl.registerLazySingleton(() => AddCentralMedicineUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCentralMedicineUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCentralMedicineUseCase(sl()));

  // Use Cases - Admin Inventory
  sl.registerLazySingleton(() => GetMachineInventoryUseCase(sl()));
  sl.registerLazySingleton(() => AssignOrUpdateInventorySlotUseCase(sl()));
  sl.registerLazySingleton(() => RestockInventorySlotUseCase(sl()));
  sl.registerLazySingleton(() => ClearInventorySlotUseCase(sl()));

  // Use Cases - Admin Orders
  sl.registerLazySingleton(() => GetAdminOrdersUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminOrderDetailUseCase(sl()));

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

  sl.registerFactory(
    () => AdminMachinesCubit(
      getAdminMachinesUseCase: sl(),
      createMachineUseCase: sl(),
      updateMachineUseCase: sl(),
      updateMachineStatusUseCase: sl(),
      deleteMachineUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => AdminMedicineCatalogCubit(
      getCentralMedicinesUseCase: sl(),
      uploadMedicineImageUseCase: sl(),
      addCentralMedicineUseCase: sl(),
      updateCentralMedicineUseCase: sl(),
      deleteCentralMedicineUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => AdminInventoryCubit(
      getMachineInventoryUseCase: sl(),
      assignOrUpdateInventorySlotUseCase: sl(),
      restockInventorySlotUseCase: sl(),
      clearInventorySlotUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => AdminOrdersCubit(
      getAdminOrdersUseCase: sl(),
      getAdminOrderDetailUseCase: sl(),
    ),
  );

  if (!sl.isRegistered<LocationService>()) {
    sl.registerLazySingleton<LocationService>(() => LocationService());
  }

  // User DataSource
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(firestore: sl()),
  );
  //UserCartCubit مسجل LazySingleton عشان السلة تفضل محتفظة بمنتجاتها وأنت بتتنقل بين الرئيسية وتفاصيل المنتج والـ Checkout، و UserProfileCubit بننشئه في UserHomeView بـ initialUser!).

  // User Repositories
  sl.registerLazySingleton<UserStoreRepository>(
    () => UserStoreRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<UserCheckoutRepository>(
    () => UserCheckoutRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<UserProfileRepository>(
    () => UserProfileRepositoryImpl(
      remoteDataSource: sl(),
      imageUploadService: sl(),
    ),
  );

  // User Cubits
  sl.registerFactory(
    () => UserStoreCubit(repository: sl(), locationService: sl()),
  );
  sl.registerLazySingleton(() => UserCartCubit(checkoutRepository: sl()));
  sl.registerFactory(() => UserOrdersCubit(checkoutRepository: sl()));
}
