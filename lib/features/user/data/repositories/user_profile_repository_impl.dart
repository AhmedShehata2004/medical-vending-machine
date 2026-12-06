import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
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
}