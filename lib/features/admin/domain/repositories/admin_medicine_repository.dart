import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import '../../../../core/services/image_upload_service.dart';
import '../entities/admin_medicine_entity.dart';

abstract class AdminMedicineRepository {
  Future<Either<Failure, List<AdminMedicineEntity>>> getAllMedicines();

  Future<Either<Failure, String>> uploadMedicineImage(
    ImageUploadPayload payload,
  );

  Future<Either<Failure, AdminMedicineEntity>> addMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  });

  Future<Either<Failure, AdminMedicineEntity>> updateMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  });

  Future<Either<Failure, Unit>> deleteMedicine({
    required String medicineId,
    required String currentAdminId,
  });
}