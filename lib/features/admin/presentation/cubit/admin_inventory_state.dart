import 'package:equatable/equatable.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';

abstract class AdminInventoryState extends Equatable {
  const AdminInventoryState();

  @override
  List<Object?> get props => [];
}

class AdminInventoryInitial extends AdminInventoryState {
  const AdminInventoryInitial();
}

class AdminInventoryLoading extends AdminInventoryState {
  const AdminInventoryLoading();
}

class AdminInventoryLoaded extends AdminInventoryState {
  final String machineId;
  final List<MachineInventorySlotEntity> slots;

  const AdminInventoryLoaded({
    required this.machineId,
    required this.slots,
  });

  AdminInventoryLoaded copyWith({
    String? machineId,
    List<MachineInventorySlotEntity>? slots,
  }) {
    return AdminInventoryLoaded(
      machineId: machineId ?? this.machineId,
      slots: slots ?? this.slots,
    );
  }

  @override
  List<Object?> get props => [machineId, slots];
}

class AdminInventoryActionLoading extends AdminInventoryState {
  final String machineId;
  final List<MachineInventorySlotEntity> slots;
  final String slotId;

  const AdminInventoryActionLoading({
    required this.machineId,
    required this.slots,
    required this.slotId,
  });

  @override
  List<Object?> get props => [machineId, slots, slotId];
}

class AdminInventoryActionSuccess extends AdminInventoryState {
  final String machineId;
  final List<MachineInventorySlotEntity> slots;
  final String message;

  const AdminInventoryActionSuccess({
    required this.machineId,
    required this.slots,
    required this.message,
  });

  @override
  List<Object?> get props => [machineId, slots, message];
}

class AdminInventoryError extends AdminInventoryState {
  final String message;
  final String? machineId;
  final List<MachineInventorySlotEntity> slots;

  const AdminInventoryError({
    required this.message,
    this.machineId,
    this.slots = const [],
  });

  @override
  List<Object?> get props => [message, machineId, slots];
}