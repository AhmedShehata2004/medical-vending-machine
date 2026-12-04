import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/admin_order_entity.dart';
import '../../domain/usecases/admin_order_usecases.dart';
import 'admin_orders_state.dart';

class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  final GetAdminOrdersUseCase getAdminOrdersUseCase;
  final GetAdminOrderDetailUseCase getAdminOrderDetailUseCase;

  AdminOrdersCubit({
    required this.getAdminOrdersUseCase,
    required this.getAdminOrderDetailUseCase,
  }) : super(const AdminOrdersInitial());

  List<AdminOrderEntity> get _currentOrders {
    final current = state;
    if (current is AdminOrdersLoaded) return current.orders;
    if (current is AdminOrderDetailLoading) return current.orders;
    if (current is AdminOrderDetailLoaded) return current.orders;
    if (current is AdminOrdersError) return current.orders;
    return const [];
  }

  String? get _currentMachineId {
    final current = state;
    if (current is AdminOrdersLoaded) return current.selectedMachineId;
    if (current is AdminOrderDetailLoading) return current.selectedMachineId;
    if (current is AdminOrderDetailLoaded) return current.selectedMachineId;
    return null;
  }

  String? get _currentDispenseStatus {
    final current = state;
    if (current is AdminOrdersLoaded) return current.selectedDispenseStatus;
    if (current is AdminOrderDetailLoading) return current.selectedDispenseStatus;
    if (current is AdminOrderDetailLoaded) return current.selectedDispenseStatus;
    return null;
  }

  Future<void> loadOrders({
    required String adminId,
    String? machineId,
    String? dispenseStatus,
  }) async {
    emit(const AdminOrdersLoading());
    final result = await getAdminOrdersUseCase(
      GetAdminOrdersParams(
        adminId: adminId,
        machineId: machineId,
        dispenseStatus: dispenseStatus,
      ),
    );
    result.fold(
      (failure) => emit(AdminOrdersError(message: failure.message)),
      (orders) => emit(AdminOrdersLoaded(
        orders: orders,
        selectedMachineId: machineId,
        selectedDispenseStatus: dispenseStatus,
      )),
    );
  }

  Future<void> filterByMachine({
    required String adminId,
    String? machineId,
  }) async {
    await loadOrders(
      adminId: adminId,
      machineId: machineId,
      dispenseStatus: _currentDispenseStatus,
    );
  }

  Future<void> loadOrderDetail({
    required String orderId,
    required String adminId,
  }) async {
    final previousOrders = _currentOrders;
    final machineFilter = _currentMachineId;
    final statusFilter = _currentDispenseStatus;

    emit(AdminOrderDetailLoading(
      orders: previousOrders,
      selectedMachineId: machineFilter,
      selectedDispenseStatus: statusFilter,
    ));

    final result = await getAdminOrderDetailUseCase(
      GetAdminOrderDetailParams(orderId: orderId, adminId: adminId),
    );

    result.fold(
      (failure) => emit(AdminOrdersError(
        message: failure.message,
        orders: previousOrders,
      )),
      (order) => emit(AdminOrderDetailLoaded(
        orders: previousOrders,
        order: order,
        selectedMachineId: machineFilter,
        selectedDispenseStatus: statusFilter,
      )),
    );
  }
}