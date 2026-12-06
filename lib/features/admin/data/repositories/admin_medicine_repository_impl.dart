import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/di/injection_container.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../../domain/repositories/admin_medicine_repository.dart';
import '../datasources/admin_remote_data_source.dart';
import '../models/admin_medicine_model.dart';

class AdminMedicineRepositoryImpl implements AdminMedicineRepository {
  final AdminRemoteDataSource remoteDataSource;
  final ImageUploadService imageUploadService;

  AdminMedicineRepositoryImpl({
    required this.remoteDataSource,
    required this.imageUploadService,
  });

  @override
  Future<Either<Failure, List<AdminMedicineEntity>>> getAllMedicines() async {
    return _guard(
      () => remoteDataSource.getAllMedicines(),
      requireInternet: false,
    );
  }

  @override
  Future<Either<Failure, String>> uploadMedicineImage(
    ImageUploadPayload payload,
  ) async {
    return _guard(() => imageUploadService.uploadImage(payload));
  }

  @override
  Future<Either<Failure, AdminMedicineEntity>> addMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  }) async {
    return _guard(
      () => remoteDataSource.addMedicine(
        AdminMedicineModel.fromEntity(medicine),
        currentAdminId,
      ),
    );
  }

  @override
  Future<Either<Failure, AdminMedicineEntity>> updateMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  }) async {
    return _guard(
      () => remoteDataSource.updateMedicine(
        AdminMedicineModel.fromEntity(medicine),
        currentAdminId,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteMedicine({
    required String medicineId,
    required String currentAdminId,
  }) async {
    return _guard(() async {
      final deletedImageUrl = await remoteDataSource.deleteMedicine(
        medicineId: medicineId,
        currentAdminId: currentAdminId,
      );
      if (deletedImageUrl.isNotEmpty) {
        try {
          await imageUploadService.deleteImageByUrl(deletedImageUrl);
        } catch (_) {}
      }
      return unit;
    });
  }

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() action, {
    bool requireInternet = true,
  }) async {
    if (requireInternet && !await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final result = await action().timeout(const Duration(seconds: 12));
      return Right(result);
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(
        NetworkFailure('الإنترنت ضعيف جداً، انتهت مهلة الاتصال بالخادم'),
      );
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ImageUploadException catch (e) {
      return Left(ImageUploadFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'network-request-failed') {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'خطأ في الاتصال بقاعدة البيانات'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}