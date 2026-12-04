import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import '../entities/admin_order_entity.dart';
import '../repositories/admin_order_repository.dart';

class GetAdminOrdersUseCase
    implements BaseUseCase<List<AdminOrderEntity>, GetAdminOrdersParams> {
  final AdminOrderRepository repository;
  const GetAdminOrdersUseCase(this.repository);

  @override
  Future<Either<Failure, List<AdminOrderEntity>>> call(
    GetAdminOrdersParams params,
  ) {
    return repository.getAdminOrders(
      adminId: params.adminId,
      machineId: params.machineId,
      dispenseStatus: params.dispenseStatus,
    );
  }
}

class GetAdminOrdersParams extends Equatable {
  final String adminId;
  final String? machineId;
  final String? dispenseStatus;
  const GetAdminOrdersParams({
    required this.adminId,
    this.machineId,
    this.dispenseStatus,
  });

  @override
  List<Object?> get props => [adminId, machineId, dispenseStatus];
}

class GetAdminOrderDetailUseCase
    implements BaseUseCase<AdminOrderEntity, GetAdminOrderDetailParams> {
  final AdminOrderRepository repository;
  const GetAdminOrderDetailUseCase(this.repository);

  @override
  Future<Either<Failure, AdminOrderEntity>> call(
    GetAdminOrderDetailParams params,
  ) {
    return repository.getOrderById(
      orderId: params.orderId,
      adminId: params.adminId,
    );
  }
}

class GetAdminOrderDetailParams extends Equatable {
  final String orderId;
  final String adminId;
  const GetAdminOrderDetailParams({
    required this.orderId,
    required this.adminId,
  });

  @override
  List<Object?> get props => [orderId, adminId];
}