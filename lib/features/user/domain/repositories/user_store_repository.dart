import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/user_machine_entity.dart';
import '../entities/user_medicine_slot_entity.dart';

abstract class UserStoreRepository {
  Stream<List<UserMachineEntity>> watchActiveMachines();

  Stream<List<UserMedicineSlotEntity>> watchMachineAvailableMedicines(
    String machineId,
  );

  Future<Either<Failure, List<CrossMachineSearchResultEntity>>>
      searchMedicineAcrossMachines({
    required String query,
    required List<UserMachineEntity> machines,
  });
}