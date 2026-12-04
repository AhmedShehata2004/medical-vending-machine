import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import '../entities/admin_order_entity.dart';

abstract class AdminOrderRepository {
  Future<Either<Failure, List<AdminOrderEntity>>> getAdminOrders({
    required String adminId,
    String? machineId,
    String? dispenseStatus,
  });

  Future<Either<Failure, AdminOrderEntity>> getOrderById({
    required String orderId,
    required String adminId,
  });
}