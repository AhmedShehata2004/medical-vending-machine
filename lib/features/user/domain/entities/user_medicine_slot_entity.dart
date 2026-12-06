import 'package:equatable/equatable.dart';
import 'user_machine_entity.dart';

class UserMedicineSlotEntity extends Equatable {
  final String slotId;
  final String machineId;
  final String medicineId;
  final String name;
  final String activeIngredient;
  final String category;
  final String imageUrl;
  final double price;
  final int stock;
  final int maxCapacity;

  const UserMedicineSlotEntity({
    required this.slotId,
    required this.machineId,
    required this.medicineId,
    required this.name,
    required this.activeIngredient,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.stock,
    this.maxCapacity = 10,
  });

  bool get isAvailable => stock > 0;
  bool get isLowStock => stock > 0 && stock <= 3;

  @override
  List<Object?> get props => [
        slotId,
        machineId,
        medicineId,
        name,
        activeIngredient,
        category,
        imageUrl,
        price,
        stock,
        maxCapacity,
      ];
}

class CrossMachineSearchResultEntity extends Equatable {
  final UserMedicineSlotEntity slot;
  final UserMachineEntity machine;

  const CrossMachineSearchResultEntity({
    required this.slot,
    required this.machine,
  });

  @override
  List<Object?> get props => [slot, machine];
}