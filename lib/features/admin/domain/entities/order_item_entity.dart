import 'package:equatable/equatable.dart';

class OrderItemEntity extends Equatable {
  final String medicineId;
  final String slotId;
  final String name;
  final double price;
  final int quantity;
  final double totalPrice;

  const OrderItemEntity({
    required this.medicineId,
    required this.slotId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.totalPrice,
  });

  @override
  List<Object?> get props => [
        medicineId,
        slotId,
        name,
        price,
        quantity,
        totalPrice,
      ];
}