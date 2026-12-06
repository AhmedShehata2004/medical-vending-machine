import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/di/injection_container.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/network/network_info.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/admin_order_entity.dart';
import '../../domain/repositories/admin_order_repository.dart';
import '../datasources/admin_remote_data_source.dart';

class AdminOrderRepositoryImpl implements AdminOrderRepository {
  final AdminRemoteDataSource remoteDataSource;

  AdminOrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<AdminOrderEntity>>> getAdminOrders({
    required String adminId,
    String? machineId,
    String? dispenseStatus,
  }) async {
    return _guard(
      () => remoteDataSource.getAdminOrders(
        adminId: adminId,
        machineId: machineId,
        dispenseStatus: dispenseStatus,
      ),
      requireInternet: false,
    );
  }

  @override
  Future<Either<Failure, AdminOrderEntity>> getOrderById({
    required String orderId,
    required String adminId,
  }) async {
    return _guard(
      () => remoteDataSource.getOrderById(
        orderId: orderId,
        adminId: adminId,
      ),
      requireInternet: false,
    );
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