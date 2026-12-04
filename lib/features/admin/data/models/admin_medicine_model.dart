import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/admin_medicine_entity.dart';

class AdminMedicineModel extends AdminMedicineEntity {
  const AdminMedicineModel({
    required super.medicineId,
    required super.name,
    required super.activeIngredient,
    required super.category,
    required super.defaultPrice,
    required super.imageUrl,
    required super.createdByAdminId,
    super.createdAt,
    super.updatedAt,
  });

  factory AdminMedicineModel.fromEntity(AdminMedicineEntity entity) {
    return AdminMedicineModel(
      medicineId: entity.medicineId,
      name: entity.name,
      activeIngredient: entity.activeIngredient,
      category: entity.category,
      defaultPrice: entity.defaultPrice,
      imageUrl: entity.imageUrl,
      createdByAdminId: entity.createdByAdminId,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AdminMedicineModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return AdminMedicineModel(
      medicineId: data['medicineId'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      activeIngredient: data['activeIngredient'] as String? ?? '',
      category: data['category'] as String? ?? '',
      defaultPrice: (data['defaultPrice'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      createdByAdminId: data['createdByAdminId'] as String? ?? 'system',
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'medicineId': medicineId,
      'name': name,
      'activeIngredient': activeIngredient,
      'category': category,
      'defaultPrice': defaultPrice,
      'imageUrl': imageUrl,
      'createdByAdminId': createdByAdminId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'activeIngredient': activeIngredient,
      'category': category,
      'defaultPrice': defaultPrice,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}