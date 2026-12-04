  import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import '../entities/machine_inventory_slot_entity.dart';

abstract class AdminInventoryRepository {
  Future<Either<Failure, List<MachineInventorySlotEntity>>> getMachineInventory({
    required String machineId,
    required String adminId,
  });

  Future<Either<Failure, MachineInventorySlotEntity>> assignOrUpdateSlot({
    required String adminId,
    required MachineInventorySlotEntity slot,
  });

  Future<Either<Failure, Unit>> restockSlot({
    required String machineId,
    required String adminId,
    required String slotId,
    required int newStock,
  });

  Future<Either<Failure, Unit>> clearSlot({
    required String machineId,
    required String adminId,
    required String slotId,
  });
}