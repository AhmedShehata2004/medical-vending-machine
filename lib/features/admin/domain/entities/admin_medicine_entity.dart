import 'package:equatable/equatable.dart';

class AdminMedicineEntity extends Equatable {
  final String medicineId;
  final String name;
  final String activeIngredient;
  final String category;
  final double defaultPrice;
  final String imageUrl;
  final String createdByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminMedicineEntity({
    required this.medicineId,
    required this.name,
    required this.activeIngredient,
    required this.category,
    required this.defaultPrice,
    required this.imageUrl,
    required this.createdByAdminId,
    this.createdAt,
    this.updatedAt,
  });

  bool get isSystemSeeded => createdByAdminId == 'system';
  bool canEditOrDelete(String currentAdminUid) =>
      createdByAdminId == currentAdminUid;

  AdminMedicineEntity copyWith({
    String? medicineId,
    String? name,
    String? activeIngredient,
    String? category,
    double? defaultPrice,
    String? imageUrl,
    String? createdByAdminId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AdminMedicineEntity(
      medicineId: medicineId ?? this.medicineId,
      name: name ?? this.name,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      category: category ?? this.category,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      createdByAdminId: createdByAdminId ?? this.createdByAdminId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        medicineId,
        name,
        activeIngredient,
        category,
        defaultPrice,
        imageUrl,
        createdByAdminId,
        createdAt,
        updatedAt,
      ];
}