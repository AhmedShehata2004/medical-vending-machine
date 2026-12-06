import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_order_entity.dart';

class UserOrderItemModel extends UserOrderItemEntity {
  const UserOrderItemModel({
    required super.medicineId,
    required super.slotId,
    required super.name,
    required super.price,
    required super.quantity,
    required super.totalPrice,
  });

  factory UserOrderItemModel.fromEntity(UserOrderItemEntity entity) {
    return UserOrderItemModel(
      medicineId: entity.medicineId,
      slotId: entity.slotId,
      name: entity.name,
      price: entity.price,
      quantity: entity.quantity,
      totalPrice: entity.totalPrice,
    );
  }

  factory UserOrderItemModel.fromMap(Map<String, dynamic> map) {
    final price = (map['price'] as num?)?.toDouble() ?? 0.0;
    final qty = (map['quantity'] as num?)?.toInt() ?? 1;
    final total = (map['totalPrice'] as num?)?.toDouble() ?? (price * qty);

    return UserOrderItemModel(
      medicineId: map['medicineId'] as String? ?? '',
      slotId: map['slotId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      price: price,
      quantity: qty,
      totalPrice: total,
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

class UserOrderModel extends UserOrderEntity {
  const UserOrderModel({
    required super.orderId,
    required super.userId,
    required super.adminId,
    required super.machineId,
    required super.userName,
    required super.userEmail,
    required super.machineName,
    required super.machineAddress,
    required super.items,
    required super.finalTotal,
    required super.paymentMethod,
    required super.cardNumberMasked,
    super.dispenseStatus = 'dispensed',
    super.createdAt,
  });

  factory UserOrderModel.fromEntity(UserOrderEntity entity) {
    return UserOrderModel(
      orderId: entity.orderId,
      userId: entity.userId,
      adminId: entity.adminId,
      machineId: entity.machineId,
      userName: entity.userName,
      userEmail: entity.userEmail,
      machineName: entity.machineName,
      machineAddress: entity.machineAddress,
      items: entity.items,
      finalTotal: entity.finalTotal,
      paymentMethod: entity.paymentMethod,
      cardNumberMasked: entity.cardNumberMasked,
      dispenseStatus: entity.dispenseStatus,
      createdAt: entity.createdAt,
    );
  }

  factory UserOrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final rawItems = data['items'] as List<dynamic>? ?? const [];

    return UserOrderModel(
      orderId: data['orderId'] as String? ?? doc.id,
      userId: data['userId'] as String? ?? '',
      adminId: data['adminId'] as String? ?? '',
      machineId: data['machineId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      machineName: data['machineName'] as String? ?? '',
      machineAddress: data['machineAddress'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(UserOrderItemModel.fromMap)
          .toList(),
      finalTotal: (data['finalTotal'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: data['paymentMethod'] as String? ?? 'Visa (Mock)',
      cardNumberMasked: data['cardNumberMasked'] as String? ?? 'N/A',
      dispenseStatus: data['dispenseStatus'] as String? ?? 'dispensed',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'adminId': adminId,
      'machineId': machineId,
      'userName': userName,
      'userEmail': userEmail,
      'machineName': machineName,
      'machineAddress': machineAddress,
      'items': items
          .map((e) => UserOrderItemModel.fromEntity(e).toMap())
          .toList(),
      'finalTotal': finalTotal,
      'paymentMethod': paymentMethod,
      'cardNumberMasked': cardNumberMasked,
      'dispenseStatus': dispenseStatus,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}