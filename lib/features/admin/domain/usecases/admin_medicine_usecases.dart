import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import '../../../../core/services/image_upload_service.dart';
import '../entities/admin_medicine_entity.dart';
import '../repositories/admin_medicine_repository.dart';

class GetCentralMedicinesUseCase
    implements BaseUseCase<List<AdminMedicineEntity>, NoParams> {
  final AdminMedicineRepository repository;
  const GetCentralMedicinesUseCase(this.repository);

  @override
  Future<Either<Failure, List<AdminMedicineEntity>>> call(NoParams params) {
    return repository.getAllMedicines();
  }
}

class UploadMedicineImageUseCase
    implements BaseUseCase<String, UploadMedicineImageParams> {
  final AdminMedicineRepository repository;
  const UploadMedicineImageUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(UploadMedicineImageParams params) {
    return repository.uploadMedicineImage(params.payload);
  }
}

class UploadMedicineImageParams extends Equatable {
  final ImageUploadPayload payload;
  const UploadMedicineImageParams({required this.payload});

  @override
  List<Object?> get props => [payload];
}

class AddCentralMedicineUseCase
    implements BaseUseCase<AdminMedicineEntity, AddCentralMedicineParams> {
  final AdminMedicineRepository repository;
  const AddCentralMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, AdminMedicineEntity>> call(
    AddCentralMedicineParams params,
  ) {
    return repository.addMedicine(
      medicine: params.medicine,
      currentAdminId: params.currentAdminId,
    );
  }
}

class AddCentralMedicineParams extends Equatable {
  final AdminMedicineEntity medicine;
  final String currentAdminId;
  const AddCentralMedicineParams({
    required this.medicine,
    required this.currentAdminId,
  });

  @override
  List<Object?> get props => [medicine, currentAdminId];
}

class UpdateCentralMedicineUseCase
    implements BaseUseCase<AdminMedicineEntity, UpdateCentralMedicineParams> {
  final AdminMedicineRepository repository;
  const UpdateCentralMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, AdminMedicineEntity>> call(
    UpdateCentralMedicineParams params,
  ) {
    return repository.updateMedicine(
      medicine: params.medicine,
      currentAdminId: params.currentAdminId,
    );
  }
}

class UpdateCentralMedicineParams extends Equatable {
  final AdminMedicineEntity medicine;
  final String currentAdminId;
  const UpdateCentralMedicineParams({
    required this.medicine,
    required this.currentAdminId,
  });

  @override
  List<Object?> get props => [medicine, currentAdminId];
}

class DeleteCentralMedicineUseCase
    implements BaseUseCase<Unit, DeleteCentralMedicineParams> {
  final AdminMedicineRepository repository;
  const DeleteCentralMedicineUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteCentralMedicineParams params) {
    return repository.deleteMedicine(
      medicineId: params.medicineId,
      currentAdminId: params.currentAdminId,
    );
  }
}

class DeleteCentralMedicineParams extends Equatable {
  final String medicineId;
  final String currentAdminId;
  const DeleteCentralMedicineParams({
    required this.medicineId,
    required this.currentAdminId,
  });

  @override
  List<Object?> get props => [medicineId, currentAdminId];
}