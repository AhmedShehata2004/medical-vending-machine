import 'package:equatable/equatable.dart';
import '../../domain/entities/admin_medicine_entity.dart';

abstract class AdminMedicineCatalogState extends Equatable {
  const AdminMedicineCatalogState();

  @override
  List<Object?> get props => [];
}

class AdminCatalogInitial extends AdminMedicineCatalogState {
  const AdminCatalogInitial();
}

class AdminCatalogLoading extends AdminMedicineCatalogState {
  const AdminCatalogLoading();
}

class AdminCatalogLoaded extends AdminMedicineCatalogState {
  final List<AdminMedicineEntity> medicines;
  final String? pendingImageUrl;

  const AdminCatalogLoaded({
    required this.medicines,
    this.pendingImageUrl,
  });

  AdminCatalogLoaded copyWith({
    List<AdminMedicineEntity>? medicines,
    String? pendingImageUrl,
    bool clearPendingImage = false,
  }) {
    return AdminCatalogLoaded(
      medicines: medicines ?? this.medicines,
      pendingImageUrl:
          clearPendingImage ? null : (pendingImageUrl ?? this.pendingImageUrl),
    );
  }

  @override
  List<Object?> get props => [medicines, pendingImageUrl];
}

class AdminMedicineImageUploading extends AdminMedicineCatalogState {
  final List<AdminMedicineEntity> medicines;

  const AdminMedicineImageUploading({required this.medicines});

  @override
  List<Object?> get props => [medicines];
}

class AdminMedicineImageUploaded extends AdminMedicineCatalogState {
  final List<AdminMedicineEntity> medicines;
  final String imageUrl;

  const AdminMedicineImageUploaded({
    required this.medicines,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [medicines, imageUrl];
}

class AdminCatalogActionLoading extends AdminMedicineCatalogState {
  final List<AdminMedicineEntity> medicines;

  const AdminCatalogActionLoading({required this.medicines});

  @override
  List<Object?> get props => [medicines];
}

class AdminCatalogActionSuccess extends AdminMedicineCatalogState {
  final List<AdminMedicineEntity> medicines;
  final String message;

  const AdminCatalogActionSuccess({
    required this.medicines,
    required this.message,
  });

  @override
  List<Object?> get props => [medicines, message];
}

class AdminCatalogError extends AdminMedicineCatalogState {
  final String message;
  final List<AdminMedicineEntity> medicines;

  const AdminCatalogError({
    required this.message,
    this.medicines = const [],
  });

  @override
  List<Object?> get props => [message, medicines];
}