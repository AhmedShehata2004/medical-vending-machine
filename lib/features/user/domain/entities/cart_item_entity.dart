import 'package:equatable/equatable.dart';

class CartItemEntity extends Equatable {
  final String slotId;
  final String medicineId;
  final String machineId;
  final String name;
  final String activeIngredient;
  final String category;
  final String imageUrl;
  final double price;
  final int quantity;
  final int maxAvailableStock;

  const CartItemEntity({
    required this.slotId,
    required this.medicineId,
    required this.machineId,
    required this.name,
    required this.activeIngredient,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.maxAvailableStock,
  });

  double get totalPrice => price * quantity;

  CartItemEntity copyWith({
    double? price,
    int? quantity,
    int? maxAvailableStock,
  }) {
    return CartItemEntity(
      slotId: slotId,
      medicineId: medicineId,
      machineId: machineId,
      name: name,
      activeIngredient: activeIngredient,
      category: category,
      imageUrl: imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      maxAvailableStock: maxAvailableStock ?? this.maxAvailableStock,
    );
  }

  @override
  List<Object?> get props => [
        slotId,
        medicineId,
        machineId,
        name,
        activeIngredient,
        category,
        imageUrl,
        price,
        quantity,
        maxAvailableStock,
      ];
}