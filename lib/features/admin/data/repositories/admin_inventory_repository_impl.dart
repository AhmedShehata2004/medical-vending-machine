import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/di/injection_container.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';
import '../../domain/repositories/admin_inventory_repository.dart';
import '../datasources/admin_remote_data_source.dart';
import '../models/machine_inventory_slot_model.dart';

class AdminInventoryRepositoryImpl implements AdminInventoryRepository {
  final AdminRemoteDataSource remoteDataSource;

  AdminInventoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<MachineInventorySlotEntity>>> getMachineInventory({
    required String machineId,
    required String adminId,
  }) async {
    return _guard(
      () => remoteDataSource.getMachineInventory(
        machineId: machineId,
        adminId: adminId,
      ),
      requireInternet: false,
    );
  }

  @override
  Future<Either<Failure, MachineInventorySlotEntity>> assignOrUpdateSlot({
    required String adminId,
    required MachineInventorySlotEntity slot,
  }) async {
    return _guard(
      () => remoteDataSource.assignOrUpdateSlot(
        adminId: adminId,
        slot: MachineInventorySlotModel.fromEntity(slot),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> restockSlot({
    required String machineId,
    required String adminId,
    required String slotId,
    required int newStock,
  }) async {
    return _guard(() async {
      await remoteDataSource.restockSlot(
        machineId: machineId,
        adminId: adminId,
        slotId: slotId,
        newStock: newStock,
      );
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> clearSlot({
    required String machineId,
    required String adminId,
    required String slotId,
  }) async {
    return _guard(() async {
      await remoteDataSource.clearSlot(
        machineId: machineId,
        adminId: adminId,
        slotId: slotId,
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