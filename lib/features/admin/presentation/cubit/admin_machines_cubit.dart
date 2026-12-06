import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/admin_machine_entity.dart';
import '../../domain/usecases/admin_machine_usecases.dart';
import 'admin_machines_state.dart';

class AdminMachinesCubit extends Cubit<AdminMachinesState> {
  final GetAdminMachinesUseCase getAdminMachinesUseCase;
  final CreateMachineUseCase createMachineUseCase;
  final UpdateMachineUseCase updateMachineUseCase;
  final UpdateMachineStatusUseCase updateMachineStatusUseCase;
  final DeleteMachineUseCase deleteMachineUseCase;

  StreamSubscription<List<AdminMachineEntity>>? _machinesSubscription;

  AdminMachinesCubit({
    required this.getAdminMachinesUseCase,
    required this.createMachineUseCase,
    required this.updateMachineUseCase,
    required this.updateMachineStatusUseCase,
    required this.deleteMachineUseCase,
  }) : super(const AdminMachinesInitial());

  List<AdminMachineEntity> get _currentMachines {
    final current = state;
    if (current is AdminMachinesLoaded) return current.machines;
    if (current is AdminMachineActionLoading) return current.machines;
    if (current is AdminMachineActionSuccess) return current.machines;
    if (current is AdminMachinesError) return current.machines;
    return const [];
  }

  void watchMachines(String adminId) {
    _machinesSubscription?.cancel();
    emit(const AdminMachinesLoading());
    _machinesSubscription = getAdminMachinesUseCase.repository
        .watchAdminMachines(adminId)
        .listen(
      (machines) {
        if (!isClosed) emit(AdminMachinesLoaded(machines: machines));
      },
      onError: (error) {
        if (!isClosed) {
          emit(AdminMachinesError(
            message: 'تعذر مزامنة الماكينات: $error',
            machines: _currentMachines,
          ));
        }
      },
    );
  }

  @override
  Future<void> close() {
    _machinesSubscription?.cancel();
    return super.close();
  }

  Future<void> loadMachines(String adminId) async {
    emit(const AdminMachinesLoading());
    final result = await getAdminMachinesUseCase(
      GetAdminMachinesParams(adminId: adminId),
    );
    result.fold(
      (failure) => emit(AdminMachinesError(message: failure.message)),
      (machines) => emit(AdminMachinesLoaded(machines: machines)),
    );
  }

  Future<void> createMachine(AdminMachineEntity machine) async {
    final previous = _currentMachines;
    emit(AdminMachineActionLoading(
      machines: previous,
      actionLabel: 'جاري إضافة الماكينة...',
    ));

    final result = await createMachineUseCase(
      CreateMachineParams(machine: machine),
    );

    result.fold(
      (failure) => emit(AdminMachinesError(
        message: failure.message,
        machines: previous,
      )),
      (created) {
        final updated = [created, ...previous];
        emit(AdminMachineActionSuccess(
          machines: updated,
          message: 'تمت إضافة الماكينة بنجاح',
        ));
        emit(AdminMachinesLoaded(machines: updated));
      },
    );
  }

  Future<void> updateMachine({
    required AdminMachineEntity machine,
    required String currentAdminId,
  }) async {
    final previous = _currentMachines;
    emit(AdminMachineActionLoading(
      machines: previous,
      actionLabel: 'جاري تحديث بيانات الماكينة...',
    ));

    final result = await updateMachineUseCase(
      UpdateMachineParams(machine: machine, currentAdminId: currentAdminId),
    );

    result.fold(
      (failure) => emit(AdminMachinesError(
        message: failure.message,
        machines: previous,
      )),
      (updatedMachine) {
        final updated = previous
            .map((m) =>
                m.machineId == updatedMachine.machineId ? updatedMachine : m)
            .toList();
        emit(AdminMachineActionSuccess(
          machines: updated,
          message: 'تم تحديث بيانات الماكينة بنجاح',
        ));
        emit(AdminMachinesLoaded(machines: updated));
      },
    );
  }

  Future<void> updateMachineStatus({
    required String machineId,
    required String adminId,
    required String status,
  }) async {
    final previous = _currentMachines;
    emit(AdminMachineActionLoading(
      machines: previous,
      actionLabel: 'جاري تغيير حالة الماكينة...',
    ));

    final result = await updateMachineStatusUseCase(
      UpdateMachineStatusParams(
        machineId: machineId,
        adminId: adminId,
        status: status,
      ),
    );

    result.fold(
      (failure) => emit(AdminMachinesError(
        message: failure.message,
        machines: previous,
      )),
      (_) {
        final updated = previous
            .map((m) =>
                m.machineId == machineId ? m.copyWith(status: status) : m)
            .toList();
        emit(AdminMachineActionSuccess(
          machines: updated,
          message: 'تم تحديث حالة الماكينة',
        ));
        emit(AdminMachinesLoaded(machines: updated));
      },
    );
  }

  Future<void> deleteMachine({
    required String machineId,
    required String adminId,
  }) async {
    final previous = _currentMachines;
    emit(AdminMachineActionLoading(
      machines: previous,
      actionLabel: 'جاري حذف الماكينة وخاناتها...',
    ));

    final result = await deleteMachineUseCase(
      DeleteMachineParams(machineId: machineId, adminId: adminId),
    );

    result.fold(
      (failure) => emit(AdminMachinesError(
        message: failure.message,
        machines: previous,
      )),
      (_) {
        final updated =
            previous.where((m) => m.machineId != machineId).toList();
        emit(AdminMachineActionSuccess(
          machines: updated,
          message: 'تم حذف الماكينة بنجاح',
        ));
        emit(AdminMachinesLoaded(machines: updated));
      },
    );
  }
}