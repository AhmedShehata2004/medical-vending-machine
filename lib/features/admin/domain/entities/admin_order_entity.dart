import 'package:equatable/equatable.dart';

import 'order_item_entity.dart';

class AdminOrderEntity extends Equatable {
  final String orderId;
  final String userId;
  final String adminId;
  final String machineId;
  final String userName;
  final String userEmail;
  final String machineName;
  final String machineAddress;
  final List<OrderItemEntity> items;
  final double finalTotal;
  final String paymentMethod;
  final String cardNumberMasked;
  final String dispenseStatus;
  final DateTime? createdAt;

  const AdminOrderEntity({
    required this.orderId,
    required this.userId,
    required this.adminId,
    required this.machineId,
    this.userName = '',
    this.userEmail = '',
    this.machineName = '',
    this.machineAddress = '',
    required this.items,
    required this.finalTotal,
    required this.paymentMethod,
    required this.cardNumberMasked,
    this.dispenseStatus = 'dispensed',
    this.createdAt,
  });

  int get totalItemsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => [
        orderId,
        userId,
        adminId,
        machineId,
        userName,
        userEmail,
        machineName,
        machineAddress,
        items,
        finalTotal,
        paymentMethod,
        cardNumberMasked,
        dispenseStatus,
        createdAt,
      ];
}