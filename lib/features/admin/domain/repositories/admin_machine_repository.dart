import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import '../entities/admin_machine_entity.dart';

abstract class AdminMachineRepository {
  Stream<List<AdminMachineEntity>> watchAdminMachines(String adminId);

  Future<Either<Failure, List<AdminMachineEntity>>> getAdminMachines(
    String adminId,
  );

  Future<Either<Failure, AdminMachineEntity>> getMachineById({
    required String machineId,
    required String adminId,
  });

  Future<Either<Failure, AdminMachineEntity>> createMachine(
    AdminMachineEntity machine,
  );

  Future<Either<Failure, AdminMachineEntity>> updateMachine({
    required AdminMachineEntity machine,
    required String currentAdminId,
  });

  Future<Either<Failure, Unit>> updateMachineStatus({
    required String machineId,
    required String adminId,
    required String status,
  });

  Future<Either<Failure, Unit>> deleteMachine({
    required String machineId,
    required String adminId,
  });
}