import 'package:equatable/equatable.dart';

class MachineInventorySlotEntity extends Equatable {
  static const List<String> allSlotIds = [
    'A1', 'A2', 'A3', 'A4', 'A5',
    'B1', 'B2', 'B3', 'B4', 'B5',
    'C1', 'C2', 'C3', 'C4', 'C5',
    'D1', 'D2', 'D3', 'D4', 'D5',
    'E1', 'E2', 'E3', 'E4', 'E5',
  ];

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
  final DateTime? updatedAt;

  const MachineInventorySlotEntity({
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
    this.updatedAt,
  });

  factory MachineInventorySlotEntity.empty({
    required String slotId,
    required String machineId,
  }) {
    return MachineInventorySlotEntity(
      slotId: slotId,
      machineId: machineId,
      medicineId: '',
      name: '',
      activeIngredient: '',
      category: '',
      imageUrl: '',
      price: 0,
      stock: 0,
    );
  }

  bool get isAssigned => medicineId.isNotEmpty;
  bool get isAvailable => stock > 0;
  bool get isLowStock => stock > 0 && stock <= 3;
  bool get isEmpty => stock == 0;

  MachineInventorySlotEntity copyWith({
    String? slotId,
    String? machineId,
    String? medicineId,
    String? name,
    String? activeIngredient,
    String? category,
    String? imageUrl,
    double? price,
    int? stock,
    int? maxCapacity,
    DateTime? updatedAt,
  }) {
    return MachineInventorySlotEntity(
      slotId: slotId ?? this.slotId,
      machineId: machineId ?? this.machineId,
      medicineId: medicineId ?? this.medicineId,
      name: name ?? this.name,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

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
        updatedAt,
      ];
}