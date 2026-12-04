import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../domain/entities/admin_medicine_entity.dart';
import '../../domain/usecases/admin_medicine_usecases.dart';
import 'admin_medicine_catalog_state.dart';

class AdminMedicineCatalogCubit extends Cubit<AdminMedicineCatalogState> {
  final GetCentralMedicinesUseCase getCentralMedicinesUseCase;
  final UploadMedicineImageUseCase uploadMedicineImageUseCase;
  final AddCentralMedicineUseCase addCentralMedicineUseCase;
  final UpdateCentralMedicineUseCase updateCentralMedicineUseCase;
  final DeleteCentralMedicineUseCase deleteCentralMedicineUseCase;

  AdminMedicineCatalogCubit({
    required this.getCentralMedicinesUseCase,
    required this.uploadMedicineImageUseCase,
    required this.addCentralMedicineUseCase,
    required this.updateCentralMedicineUseCase,
    required this.deleteCentralMedicineUseCase,
  }) : super(const AdminCatalogInitial());

  List<AdminMedicineEntity> get _currentMedicines {
    final current = state;
    if (current is AdminCatalogLoaded) return current.medicines;
    if (current is AdminMedicineImageUploading) return current.medicines;
    if (current is AdminMedicineImageUploaded) return current.medicines;
    if (current is AdminCatalogActionLoading) return current.medicines;
    if (current is AdminCatalogActionSuccess) return current.medicines;
    if (current is AdminCatalogError) return current.medicines;
    return const [];
  }

  Future<void> loadCatalog() async {
    emit(const AdminCatalogLoading());
    final result = await getCentralMedicinesUseCase(const NoParams());
    result.fold(
      (failure) => emit(AdminCatalogError(message: failure.message)),
      (medicines) => emit(AdminCatalogLoaded(medicines: medicines)),
    );
  }

  Future<void> uploadMedicineImage(ImageUploadPayload payload) async {
    final previous = _currentMedicines;
    emit(AdminMedicineImageUploading(medicines: previous));

    final result = await uploadMedicineImageUseCase(
      UploadMedicineImageParams(payload: payload),
    );

    result.fold(
      (failure) => emit(AdminCatalogError(
        message: failure.message,
        medicines: previous,
      )),
      (imageUrl) => emit(AdminMedicineImageUploaded(
        medicines: previous,
        imageUrl: imageUrl,
      )),
    );
  }

  Future<void> addMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  }) async {
    final previous = _currentMedicines;
    emit(AdminCatalogActionLoading(medicines: previous));

    final result = await addCentralMedicineUseCase(
      AddCentralMedicineParams(
        medicine: medicine,
        currentAdminId: currentAdminId,
      ),
    );

    result.fold(
      (failure) => emit(AdminCatalogError(
        message: failure.message,
        medicines: previous,
      )),
      (added) {
        final updated = [...previous, added]
          ..sort((a, b) => a.name.compareTo(b.name));
        emit(AdminCatalogActionSuccess(
          medicines: updated,
          message: 'تمت إضافة الدواء إلى الكتالوج بنجاح',
        ));
        emit(AdminCatalogLoaded(medicines: updated));
      },
    );
  }

  Future<void> updateMedicine({
    required AdminMedicineEntity medicine,
    required String currentAdminId,
  }) async {
    final previous = _currentMedicines;
    emit(AdminCatalogActionLoading(medicines: previous));

    final result = await updateCentralMedicineUseCase(
      UpdateCentralMedicineParams(
        medicine: medicine,
        currentAdminId: currentAdminId,
      ),
    );

    result.fold(
      (failure) => emit(AdminCatalogError(
        message: failure.message,
        medicines: previous,
      )),
      (updatedMed) {
        final updated = previous
            .map((m) => m.medicineId == updatedMed.medicineId ? updatedMed : m)
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        emit(AdminCatalogActionSuccess(
          medicines: updated,
          message: 'تم تحديث بيانات الدواء بنجاح',
        ));
        emit(AdminCatalogLoaded(medicines: updated));
      },
    );
  }

  Future<void> deleteMedicine({
    required String medicineId,
    required String currentAdminId,
  }) async {
    final previous = _currentMedicines;
    emit(AdminCatalogActionLoading(medicines: previous));

    final result = await deleteCentralMedicineUseCase(
      DeleteCentralMedicineParams(
        medicineId: medicineId,
        currentAdminId: currentAdminId,
      ),
    );

    result.fold(
      (failure) => emit(AdminCatalogError(
        message: failure.message,
        medicines: previous,
      )),
      (_) {
        final updated =
            previous.where((m) => m.medicineId != medicineId).toList();
        emit(AdminCatalogActionSuccess(
          medicines: updated,
          message: 'تم حذف الدواء من الكتالوج',
        ));
        emit(AdminCatalogLoaded(medicines: updated));
      },
    );
  }

  void clearPendingImage() {
    emit(AdminCatalogLoaded(
      medicines: _currentMedicines,
      pendingImageUrl: null,
    ));
  }
}