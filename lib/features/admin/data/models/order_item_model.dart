import '../../domain/entities/order_item_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.medicineId,
    required super.slotId,
    required super.name,
    required super.price,
    required super.quantity,
    required super.totalPrice,
  });

  factory OrderItemModel.fromEntity(OrderItemEntity entity) {
    return OrderItemModel(
      medicineId: entity.medicineId,
      slotId: entity.slotId,
      name: entity.name,
      price: entity.price,
      quantity: entity.quantity,
      totalPrice: entity.totalPrice,
    );
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    final price = (map['price'] as num?)?.toDouble() ?? 0.0;
    final quantity = (map['quantity'] as num?)?.toInt() ?? 1;
    final totalPrice =
        (map['totalPrice'] as num?)?.toDouble() ?? (price * quantity);

    return OrderItemModel(
      medicineId: map['medicineId'] as String? ?? '',
      slotId: map['slotId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      price: price,
      quantity: quantity,
      totalPrice: totalPrice,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medicineId': medicineId,
      'slotId': slotId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }
}