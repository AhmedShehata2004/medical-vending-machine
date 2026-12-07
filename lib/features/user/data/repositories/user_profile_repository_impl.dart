import 'dart:async';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_medical_vending_machine/features/user/data/datasource/user_remote_data_source.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserRemoteDataSource remoteDataSource;
  final ImageUploadService imageUploadService;

  UserProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.imageUploadService,
  });

  @override
  Future<Either<Failure, String>> uploadProfilePhoto(
    ImageUploadPayload payload,
  ) async {
    if (!await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final url = await imageUploadService
          .uploadImage(payload)
          .timeout(const Duration(seconds: 20));
      return Right(url);
    } on ImageUploadException catch (e) {
      return Left(ImageUploadFailure(e.message));
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(NetworkFailure('انتهت مهلة رفع الصورة، حاول مرة أخرى'));
    } catch (e) {
      return Left(ImageUploadFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateUserProfile(
    UserEntity updatedUser,
  ) async {
    if (!await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final saved = await remoteDataSource
          .updateUserProfile(updatedUser)
          .timeout(const Duration(seconds: 12));
      return Right(saved);
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(NetworkFailure('الإنترنت ضعيف، تعذر حفظ البيانات'));
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'network-request-failed') {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'تعذر تحديث الملف الشخصي'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null || user.email!.isEmpty) {
        return const Left(ServerFailure('يجب تسجيل الدخول أولاً'));
      }

      final hasPasswordProvider = user.providerData.any(
        (info) => info.providerId == 'password',
      );
      if (!hasPasswordProvider) {
        return const Left(
          ValidationFailure(
            'حسابك مرتبط بتسجيل الدخول عبر Google ولا يحتوي على كلمة مرور محلية',
          ),
        );
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user
          .reauthenticateWithCredential(credential)
          .timeout(const Duration(seconds: 12));
      await user
          .updatePassword(newPassword)
          .timeout(const Duration(seconds: 12));

      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          return const Left(
            ValidationFailure('كلمة المرور الحالية غير صحيحة'),
          );
        case 'weak-password':
          return const Left(
            ValidationFailure('كلمة المرور الجديدة ضعيفة، اختر كلمة مرور أقوى'),
          );
        case 'requires-recent-login':
          return const Left(
            ValidationFailure(
              'يرجى تسجيل الخروج وإعادة تسجيل الدخول قبل تغيير كلمة المرور',
            ),
          );
        case 'network-request-failed':
          return const Left(NetworkFailure());
        default:
          return Left(
            ServerFailure(e.message ?? 'تعذر تغيير كلمة المرور، حاول مرة أخرى'),
          );
      }
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(
        NetworkFailure('الإنترنت ضعيف، تعذر تغيير كلمة المرور'),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}