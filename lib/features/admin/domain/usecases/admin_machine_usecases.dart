import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import '../entities/admin_machine_entity.dart';
import '../repositories/admin_machine_repository.dart';

class GetAdminMachinesUseCase
    implements BaseUseCase<List<AdminMachineEntity>, GetAdminMachinesParams> {
  final AdminMachineRepository repository;
  const GetAdminMachinesUseCase(this.repository);

  @override
  Future<Either<Failure, List<AdminMachineEntity>>> call(
    GetAdminMachinesParams params,
  ) {
    return repository.getAdminMachines(params.adminId);
  }
}

class GetAdminMachinesParams extends Equatable {
  final String adminId;
  const GetAdminMachinesParams({required this.adminId});

  @override
  List<Object?> get props => [adminId];
}

class GetMachineByIdUseCase
    implements BaseUseCase<AdminMachineEntity, GetMachineByIdParams> {
  final AdminMachineRepository repository;
  const GetMachineByIdUseCase(this.repository);

  @override
  Future<Either<Failure, AdminMachineEntity>> call(
    GetMachineByIdParams params,
  ) {
    return repository.getMachineById(
      machineId: params.machineId,
      adminId: params.adminId,
    );
  }
}

class GetMachineByIdParams extends Equatable {
  final String machineId;
  final String adminId;
  const GetMachineByIdParams({
    required this.machineId,
    required this.adminId,
  });

  @override
  List<Object?> get props => [machineId, adminId];
}

class CreateMachineUseCase
    implements BaseUseCase<AdminMachineEntity, CreateMachineParams> {
  final AdminMachineRepository repository;
  const CreateMachineUseCase(this.repository);

  @override
  Future<Either<Failure, AdminMachineEntity>> call(
    CreateMachineParams params,
  ) {
    return repository.createMachine(params.machine);
  }
}

class CreateMachineParams extends Equatable {
  final AdminMachineEntity machine;
  const CreateMachineParams({required this.machine});

  @override
  List<Object?> get props => [machine];
}

class UpdateMachineUseCase
    implements BaseUseCase<AdminMachineEntity, UpdateMachineParams> {
  final AdminMachineRepository repository;
  const UpdateMachineUseCase(this.repository);

  @override
  Future<Either<Failure, AdminMachineEntity>> call(
    UpdateMachineParams params,
  ) {
    return repository.updateMachine(
      machine: params.machine,
      currentAdminId: params.currentAdminId,
    );
  }
}

class UpdateMachineParams extends Equatable {
  final AdminMachineEntity machine;
  final String currentAdminId;
  const UpdateMachineParams({
    required this.machine,
    required this.currentAdminId,
  });

  @override
  List<Object?> get props => [machine, currentAdminId];
}

class UpdateMachineStatusUseCase
    implements BaseUseCase<Unit, UpdateMachineStatusParams> {
  final AdminMachineRepository repository;
  const UpdateMachineStatusUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(UpdateMachineStatusParams params) {
    return repository.updateMachineStatus(
      machineId: params.machineId,
      adminId: params.adminId,
      status: params.status,
    );
  }
}

class UpdateMachineStatusParams extends Equatable {
  final String machineId;
  final String adminId;
  final String status;
  const UpdateMachineStatusParams({
    required this.machineId,
    required this.adminId,
    required this.status,
  });

  @override
  List<Object?> get props => [machineId, adminId, status];
}

class DeleteMachineUseCase implements BaseUseCase<Unit, DeleteMachineParams> {
  final AdminMachineRepository repository;
  const DeleteMachineUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteMachineParams params) {
    return repository.deleteMachine(
      machineId: params.machineId,
      adminId: params.adminId,
    );
  }
}

class DeleteMachineParams extends Equatable {
  final String machineId;
  final String adminId;
  const DeleteMachineParams({
    required this.machineId,
    required this.adminId,
  });

  @override
  List<Object?> get props => [machineId, adminId];
}