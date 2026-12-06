import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';

class UserMedicineSlotModel extends UserMedicineSlotEntity {
  const UserMedicineSlotModel({
    required super.slotId,
    required super.machineId,
    required super.medicineId,
    required super.name,
    required super.activeIngredient,
    required super.category,
    required super.imageUrl,
    required super.price,
    required super.stock,
    super.maxCapacity = 10,
  });

  factory UserMedicineSlotModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String machineId,
  ) {
    final data = doc.data() ?? {};

    return UserMedicineSlotModel(
      slotId: data['slotId'] as String? ?? doc.id,
      machineId: machineId,
      medicineId: data['medicineId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      activeIngredient: data['activeIngredient'] as String? ?? '',
      category: data['category'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      maxCapacity: (data['maxCapacity'] as num?)?.toInt() ?? 10,
    );
  }
}