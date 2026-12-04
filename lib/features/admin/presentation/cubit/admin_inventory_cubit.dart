import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';
import '../../domain/usecases/admin_inventory_usecases.dart';
import 'admin_inventory_state.dart';

class AdminInventoryCubit extends Cubit<AdminInventoryState> {
  final GetMachineInventoryUseCase getMachineInventoryUseCase;
  final AssignOrUpdateInventorySlotUseCase assignOrUpdateInventorySlotUseCase;
  final RestockInventorySlotUseCase restockInventorySlotUseCase;
  final ClearInventorySlotUseCase clearInventorySlotUseCase;

  AdminInventoryCubit({
    required this.getMachineInventoryUseCase,
    required this.assignOrUpdateInventorySlotUseCase,
    required this.restockInventorySlotUseCase,
    required this.clearInventorySlotUseCase,
  }) : super(const AdminInventoryInitial());

  List<MachineInventorySlotEntity> get _currentSlots {
    final current = state;
    if (current is AdminInventoryLoaded) return current.slots;
    if (current is AdminInventoryActionLoading) return current.slots;
    if (current is AdminInventoryActionSuccess) return current.slots;
    if (current is AdminInventoryError) return current.slots;
    return const [];
  }

  Future<void> loadInventory({
    required String machineId,
    required String adminId,
  }) async {
    emit(const AdminInventoryLoading());
    final result = await getMachineInventoryUseCase(
      GetMachineInventoryParams(machineId: machineId, adminId: adminId),
    );
    result.fold(
      (failure) => emit(AdminInventoryError(
        message: failure.message,
        machineId: machineId,
      )),
      (slots) => emit(AdminInventoryLoaded(
        machineId: machineId,
        slots: slots,
      )),
    );
  }

  Future<void> assignOrUpdateSlot({
    required String adminId,
    required MachineInventorySlotEntity slot,
  }) async {
    final previous = _currentSlots;
    emit(AdminInventoryActionLoading(
      machineId: slot.machineId,
      slots: previous,
      slotId: slot.slotId,
    ));

    final result = await assignOrUpdateInventorySlotUseCase(
      AssignOrUpdateSlotParams(adminId: adminId, slot: slot),
    );

    result.fold(
      (failure) => emit(AdminInventoryError(
        message: failure.message,
        machineId: slot.machineId,
        slots: previous,
      )),
      (savedSlot) {
        final updated = previous
            .map((s) => s.slotId == savedSlot.slotId ? savedSlot : s)
            .toList();
        emit(AdminInventoryActionSuccess(
          machineId: slot.machineId,
          slots: updated,
          message: 'تم حفظ الدواء في الخانة ${slot.slotId} بنجاح',
        ));
        emit(AdminInventoryLoaded(
          machineId: slot.machineId,
          slots: updated,
        ));
      },
    );
  }

  Future<void> restockSlot({
    required String machineId,
    required String adminId,
    required String slotId,
    required int newStock,
  }) async {
    final previous = _currentSlots;
    emit(AdminInventoryActionLoading(
      machineId: machineId,
      slots: previous,
      slotId: slotId,
    ));

    final result = await restockInventorySlotUseCase(
      RestockSlotParams(
        machineId: machineId,
        adminId: adminId,
        slotId: slotId,
        newStock: newStock,
      ),
    );

    result.fold(
      (failure) => emit(AdminInventoryError(
        message: failure.message,
        machineId: machineId,
        slots: previous,
      )),
      (_) {
        final updated = previous
            .map((s) => s.slotId == slotId ? s.copyWith(stock: newStock) : s)
            .toList();
        emit(AdminInventoryActionSuccess(
          machineId: machineId,
          slots: updated,
          message: 'تم تحديث مخزون الخانة $slotId إلى $newStock',
        ));
        emit(AdminInventoryLoaded(
          machineId: machineId,
          slots: updated,
        ));
      },
    );
  }

  Future<void> clearSlot({
    required String machineId,
    required String adminId,
    required String slotId,
  }) async {
    final previous = _currentSlots;
    emit(AdminInventoryActionLoading(
      machineId: machineId,
      slots: previous,
      slotId: slotId,
    ));

    final result = await clearInventorySlotUseCase(
      ClearSlotParams(
        machineId: machineId,
        adminId: adminId,
        slotId: slotId,
      ),
    );

    result.fold(
      (failure) => emit(AdminInventoryError(
        message: failure.message,
        machineId: machineId,
        slots: previous,
      )),
      (_) {
        final updated = previous
            .map((s) => s.slotId == slotId
                ? MachineInventorySlotEntity.empty(
                    slotId: slotId,
                    machineId: machineId,
                  )
                : s)
            .toList();
        emit(AdminInventoryActionSuccess(
          machineId: machineId,
          slots: updated,
          message: 'تم تفريغ الخانة $slotId بنجاح',
        ));
        emit(AdminInventoryLoaded(
          machineId: machineId,
          slots: updated,
        ));
      },
    );
  }
}