import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import '../entities/machine_inventory_slot_entity.dart';
import '../repositories/admin_inventory_repository.dart';

class GetMachineInventoryUseCase
    implements BaseUseCase<List<MachineInventorySlotEntity>, GetMachineInventoryParams> {
  final AdminInventoryRepository repository;
  const GetMachineInventoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<MachineInventorySlotEntity>>> call(
    GetMachineInventoryParams params,
  ) {
    return repository.getMachineInventory(
      machineId: params.machineId,
      adminId: params.adminId,
    );
  }
}

class GetMachineInventoryParams extends Equatable {
  final String machineId;
  final String adminId;
  const GetMachineInventoryParams({
    required this.machineId,
    required this.adminId,
  });

  @override
  List<Object?> get props => [machineId, adminId];
}

class AssignOrUpdateInventorySlotUseCase
    implements BaseUseCase<MachineInventorySlotEntity, AssignOrUpdateSlotParams> {
  final AdminInventoryRepository repository;
  const AssignOrUpdateInventorySlotUseCase(this.repository);

  @override
  Future<Either<Failure, MachineInventorySlotEntity>> call(
    AssignOrUpdateSlotParams params,
  ) {
    return repository.assignOrUpdateSlot(
      adminId: params.adminId,
      slot: params.slot,
    );
  }
}

class AssignOrUpdateSlotParams extends Equatable {
  final String adminId;
  final MachineInventorySlotEntity slot;
  const AssignOrUpdateSlotParams({
    required this.adminId,
    required this.slot,
  });

  @override
  List<Object?> get props => [adminId, slot];
}

class RestockInventorySlotUseCase implements BaseUseCase<Unit, RestockSlotParams> {
  final AdminInventoryRepository repository;
  const RestockInventorySlotUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(RestockSlotParams params) {
    return repository.restockSlot(
      machineId: params.machineId,
      adminId: params.adminId,
      slotId: params.slotId,
      newStock: params.newStock,
    );
  }
}

class RestockSlotParams extends Equatable {
  final String machineId;
  final String adminId;
  final String slotId;
  final int newStock;
  const RestockSlotParams({
    required this.machineId,
    required this.adminId,
    required this.slotId,
    required this.newStock,
  });

  @override
  List<Object?> get props => [machineId, adminId, slotId, newStock];
}

class ClearInventorySlotUseCase implements BaseUseCase<Unit, ClearSlotParams> {
  final AdminInventoryRepository repository;
  const ClearInventorySlotUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ClearSlotParams params) {
    return repository.clearSlot(
      machineId: params.machineId,
      adminId: params.adminId,
      slotId: params.slotId,
    );
  }
}

class ClearSlotParams extends Equatable {
  final String machineId;
  final String adminId;
  final String slotId;
  const ClearSlotParams({
    required this.machineId,
    required this.adminId,
    required this.slotId,
  });

  @override
  List<Object?> get props => [machineId, adminId, slotId];
}