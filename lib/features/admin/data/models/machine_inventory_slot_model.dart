import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/machine_inventory_slot_entity.dart';

class MachineInventorySlotModel extends MachineInventorySlotEntity {
  const MachineInventorySlotModel({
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
    super.updatedAt,
  });

  factory MachineInventorySlotModel.fromEntity(
    MachineInventorySlotEntity entity,
  ) {
    return MachineInventorySlotModel(
      slotId: entity.slotId,
      machineId: entity.machineId,
      medicineId: entity.medicineId,
      name: entity.name,
      activeIngredient: entity.activeIngredient,
      category: entity.category,
      imageUrl: entity.imageUrl,
      price: entity.price,
      stock: entity.stock,
      maxCapacity: entity.maxCapacity,
      updatedAt: entity.updatedAt,
    );
  }

  factory MachineInventorySlotModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String machineId,
  ) {
    final data = doc.data() ?? {};

    return MachineInventorySlotModel(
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
      updatedAt: _parseDate(data['updatedAt'] ?? data['lastRestocked']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'slotId': slotId,
      'medicineId': medicineId,
      'name': name,
      'activeIngredient': activeIngredient,
      'category': category,
      'imageUrl': imageUrl,
      'price': price,
      'stock': stock,
      'maxCapacity': maxCapacity,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}