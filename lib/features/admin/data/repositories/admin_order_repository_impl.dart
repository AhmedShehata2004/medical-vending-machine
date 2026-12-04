import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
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
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'خطأ في الاتصال بقاعدة البيانات'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}