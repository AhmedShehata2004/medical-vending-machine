import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_order_entity.dart';

class UserCartState extends Equatable {
  final List<CartItemEntity> items;
  final UserMachineEntity? activeMachine;
  final bool isProcessingCheckout;
  final String? pendingOrderId;
  final UserOrderEntity? completedOrder;
  final String? errorMessage;
  final String? outOfStockMedicineQuery;
  final bool priceUpdatedNotice;

  const UserCartState({
    this.items = const [],
    this.activeMachine,
    this.isProcessingCheckout = false,
    this.pendingOrderId,
    this.completedOrder,
    this.errorMessage,
    this.outOfStockMedicineQuery,
    this.priceUpdatedNotice = false,
  });

  bool get isEmpty => items.isEmpty;
  int get totalItemsCount => items.fold(0, (sum, i) => sum + i.quantity);
  double get finalTotal => items.fold(0.0, (sum, i) => sum + i.totalPrice);

  UserCartState copyWith({
    List<CartItemEntity>? items,
    UserMachineEntity? activeMachine,
    bool clearMachine = false,
    bool? isProcessingCheckout,
    String? pendingOrderId,
    bool clearPendingOrderId = false,
    UserOrderEntity? completedOrder,
    bool clearCompletedOrder = false,
    String? errorMessage,
    bool clearError = false,
    String? outOfStockMedicineQuery,
    bool clearOutOfStockQuery = false,
    bool? priceUpdatedNotice,
  }) {
    return UserCartState(
      items: items ?? this.items,
      activeMachine:
          clearMachine ? null : (activeMachine ?? this.activeMachine),
      isProcessingCheckout: isProcessingCheckout ?? this.isProcessingCheckout,
      pendingOrderId: clearPendingOrderId
          ? null
          : (pendingOrderId ?? this.pendingOrderId),
      completedOrder: clearCompletedOrder
          ? null
          : (completedOrder ?? this.completedOrder),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      outOfStockMedicineQuery: clearOutOfStockQuery
          ? null
          : (outOfStockMedicineQuery ?? this.outOfStockMedicineQuery),
      priceUpdatedNotice: priceUpdatedNotice ?? this.priceUpdatedNotice,
    );
  }

  @override
  List<Object?> get props => [
        items,
        activeMachine,
        isProcessingCheckout,
        pendingOrderId,
        completedOrder,
        errorMessage,
        outOfStockMedicineQuery,
        priceUpdatedNotice,
      ];
}