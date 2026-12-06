import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/di/injection_container.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../../domain/repositories/admin_machine_repository.dart';
import '../datasources/admin_remote_data_source.dart';
import '../models/admin_machine_model.dart';

class AdminMachineRepositoryImpl implements AdminMachineRepository {
  final AdminRemoteDataSource remoteDataSource;

  AdminMachineRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<AdminMachineEntity>> watchAdminMachines(String adminId) {
    return remoteDataSource.watchAdminMachines(adminId);
  }

  @override
  Future<Either<Failure, List<AdminMachineEntity>>> getAdminMachines(
    String adminId,
  ) async {
    return _guard(
      () => remoteDataSource.getAdminMachines(adminId),
      requireInternet: false,
    );
  }

  @override
  Future<Either<Failure, AdminMachineEntity>> getMachineById({
    required String machineId,
    required String adminId,
  }) async {
    return _guard(
      () => remoteDataSource.getMachineById(machineId, adminId),
      requireInternet: false,
    );
  }

  @override
  Future<Either<Failure, AdminMachineEntity>> createMachine(
    AdminMachineEntity machine,
  ) async {
    return _guard(
      () => remoteDataSource.createMachine(
        AdminMachineModel.fromEntity(machine),
      ),
    );
  }

  @override
  Future<Either<Failure, AdminMachineEntity>> updateMachine({
    required AdminMachineEntity machine,
    required String currentAdminId,
  }) async {
    return _guard(
      () => remoteDataSource.updateMachine(
        AdminMachineModel.fromEntity(machine),
        currentAdminId,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateMachineStatus({
    required String machineId,
    required String adminId,
    required String status,
  }) async {
    return _guard(() async {
      await remoteDataSource.updateMachineStatus(
        machineId: machineId,
        adminId: adminId,
        status: status,
      );
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> deleteMachine({
    required String machineId,
    required String adminId,
  }) async {
    return _guard(() async {
      await remoteDataSource.deleteMachine(
        machineId: machineId,
        adminId: adminId,
      );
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