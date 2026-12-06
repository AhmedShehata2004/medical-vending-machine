import 'package:equatable/equatable.dart';

class UserOrderItemEntity extends Equatable {
  final String medicineId;
  final String slotId;
  final String name;
  final double price;
  final int quantity;
  final double totalPrice;

  const UserOrderItemEntity({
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

class UserOrderEntity extends Equatable {
  final String orderId;
  final String userId;
  final String adminId;
  final String machineId;
  final String userName;
  final String userEmail;
  final String machineName;
  final String machineAddress;
  final List<UserOrderItemEntity> items;
  final double finalTotal;
  final String paymentMethod;
  final String cardNumberMasked;
  final String dispenseStatus;
  final DateTime? createdAt;

  const UserOrderEntity({
    required this.orderId,
    required this.userId,
    required this.adminId,
    required this.machineId,
    required this.userName,
    required this.userEmail,
    required this.machineName,
    required this.machineAddress,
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