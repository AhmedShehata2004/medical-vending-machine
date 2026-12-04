import 'package:equatable/equatable.dart';
import '../../domain/entities/admin_order_entity.dart';

abstract class AdminOrdersState extends Equatable {
  const AdminOrdersState();

  @override
  List<Object?> get props => [];
}

class AdminOrdersInitial extends AdminOrdersState {
  const AdminOrdersInitial();
}

class AdminOrdersLoading extends AdminOrdersState {
  const AdminOrdersLoading();
}

class AdminOrdersLoaded extends AdminOrdersState {
  final List<AdminOrderEntity> orders;
  final String? selectedMachineId;
  final String? selectedDispenseStatus;
  final AdminOrderEntity? selectedOrder;

  const AdminOrdersLoaded({
    required this.orders,
    this.selectedMachineId,
    this.selectedDispenseStatus,
    this.selectedOrder,
  });

  double get totalRevenue =>
      orders.fold(0.0, (sum, order) => sum + order.finalTotal);

  AdminOrdersLoaded copyWith({
    List<AdminOrderEntity>? orders,
    String? selectedMachineId,
    String? selectedDispenseStatus,
    AdminOrderEntity? selectedOrder,
  }) {
    return AdminOrdersLoaded(
      orders: orders ?? this.orders,
      selectedMachineId: selectedMachineId ?? this.selectedMachineId,
      selectedDispenseStatus:
          selectedDispenseStatus ?? this.selectedDispenseStatus,
      selectedOrder: selectedOrder ?? this.selectedOrder,
    );
  }

  @override
  List<Object?> get props => [
        orders,
        selectedMachineId,
        selectedDispenseStatus,
        selectedOrder,
      ];
}

class AdminOrderDetailLoading extends AdminOrdersState {
  final List<AdminOrderEntity> orders;
  final String? selectedMachineId;
  final String? selectedDispenseStatus;

  const AdminOrderDetailLoading({
    required this.orders,
    this.selectedMachineId,
    this.selectedDispenseStatus,
  });

  @override
  List<Object?> get props => [orders, selectedMachineId, selectedDispenseStatus];
}

class AdminOrderDetailLoaded extends AdminOrdersState {
  final List<AdminOrderEntity> orders;
  final AdminOrderEntity order;
  final String? selectedMachineId;
  final String? selectedDispenseStatus;

  const AdminOrderDetailLoaded({
    required this.orders,
    required this.order,
    this.selectedMachineId,
    this.selectedDispenseStatus,
  });

  @override
  List<Object?> get props => [
        orders,
        order,
        selectedMachineId,
        selectedDispenseStatus,
      ];
}

class AdminOrdersError extends AdminOrdersState {
  final String message;
  final List<AdminOrderEntity> orders;

  const AdminOrdersError({
    required this.message,
    this.orders = const [],
  });

  @override
  List<Object?> get props => [message, orders];
}