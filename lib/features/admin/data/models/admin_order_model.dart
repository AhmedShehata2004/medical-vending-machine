import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/admin_order_entity.dart';
import 'order_item_model.dart';

class AdminOrderModel extends AdminOrderEntity {
  const AdminOrderModel({
    required super.orderId,
    required super.userId,
    required super.adminId,
    required super.machineId,
    super.userName = '',
    super.userEmail = '',
    super.machineName = '',
    super.machineAddress = '',
    required super.items,
    required super.finalTotal,
    required super.paymentMethod,
    required super.cardNumberMasked,
    super.dispenseStatus = 'dispensed',
    super.createdAt,
  });

  factory AdminOrderModel.fromEntity(AdminOrderEntity entity) {
    return AdminOrderModel(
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

  factory AdminOrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final rawItems = data['items'] as List<dynamic>? ?? const [];

    final parsedItems = rawItems
        .whereType<Map<String, dynamic>>()
        .map(OrderItemModel.fromMap)
        .toList();

    return AdminOrderModel(
      orderId: data['orderId'] as String? ?? doc.id,
      userId: data['userId'] as String? ?? '',
      adminId: data['adminId'] as String? ?? '',
      machineId: data['machineId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      machineName: data['machineName'] as String? ?? '',
      machineAddress: data['machineAddress'] as String? ?? '',
      items: parsedItems,
      finalTotal: (data['finalTotal'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: data['paymentMethod'] as String? ?? 'Mock',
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
          .map((item) => OrderItemModel.fromEntity(item).toMap())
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