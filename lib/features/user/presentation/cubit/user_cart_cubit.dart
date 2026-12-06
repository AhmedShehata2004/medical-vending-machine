  import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_medicine_slot_entity.dart';
import '../../domain/repositories/user_checkout_repository.dart';
import 'user_cart_state.dart';

class UserCartCubit extends Cubit<UserCartState> {
  final UserCheckoutRepository checkoutRepository;

  UserCartCubit({required this.checkoutRepository})
      : super(const UserCartState());

  bool hasMachineConflict(String machineId) {
    return !state.isEmpty &&
        state.activeMachine != null &&
        state.activeMachine!.machineId != machineId;
  }

  void addToCart({
    required UserMedicineSlotEntity slot,
    required UserMachineEntity machine,
    int quantity = 1,
    bool replaceExistingMachineCart = false,
  }) {
    var currentItems = List<CartItemEntity>.from(state.items);
    if (replaceExistingMachineCart) {
      currentItems = [];
    }

    final existingIdx = currentItems.indexWhere((i) => i.slotId == slot.slotId);
    if (existingIdx != -1) {
      final existing = currentItems[existingIdx];
      final targetQty = (existing.quantity + quantity).clamp(1, slot.stock);
      currentItems[existingIdx] = existing.copyWith(
        quantity: targetQty,
        maxAvailableStock: slot.stock,
        price: slot.price,
      );
    } else {
      currentItems.add(
        CartItemEntity(
          slotId: slot.slotId,
          medicineId: slot.medicineId,
          machineId: machine.machineId,
          name: slot.name,
          activeIngredient: slot.activeIngredient,
          category: slot.category,
          imageUrl: slot.imageUrl,
          price: slot.price,
          quantity: quantity.clamp(1, slot.stock),
          maxAvailableStock: slot.stock,
        ),
      );
    }

    emit(state.copyWith(
      items: currentItems,
      activeMachine: machine,
      clearPendingOrderId: true,
      clearError: true,
      clearOutOfStockQuery: true,
      priceUpdatedNotice: false,
    ));
  }

  void updateQuantity(String slotId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(slotId);
      return;
    }

    final updated = state.items.map((item) {
      if (item.slotId != slotId) return item;
      return item.copyWith(
        quantity: newQuantity.clamp(1, item.maxAvailableStock),
      );
    }).toList();

    emit(state.copyWith(
      items: updated,
      clearPendingOrderId: true,
      clearError: true,
      priceUpdatedNotice: false,
    ));
  }

  void removeItem(String slotId) {
    final updated = state.items.where((i) => i.slotId != slotId).toList();
    emit(state.copyWith(
      items: updated,
      clearMachine: updated.isEmpty,
      clearPendingOrderId: true,
      clearError: true,
    ));
  }

  void clearCart() {
    emit(const UserCartState());
  }

  void clearCompletedOrder() {
    emit(state.copyWith(clearCompletedOrder: true));
  }

  Future<void> processCheckout({
    required UserEntity user,
    required String paymentMethod,
    required String cardNumberMasked,
  }) async {
    if (state.isProcessingCheckout ||
        state.isEmpty ||
        state.activeMachine == null) {
      return;
    }

    final orderId = state.pendingOrderId ??
        'ORD_${DateTime.now().millisecondsSinceEpoch}';

    emit(state.copyWith(
      isProcessingCheckout: true,
      pendingOrderId: orderId,
      clearError: true,
      clearOutOfStockQuery: true,
      priceUpdatedNotice: false,
    ));

    final result = await checkoutRepository.processAtomicCheckout(
      idempotencyOrderId: orderId,
      user: user,
      machine: state.activeMachine!,
      items: state.items,
      paymentMethod: paymentMethod,
      cardNumberMasked: cardNumberMasked,
    );

    if (isClosed) return;
    result.fold(
      (failure) => _handleCheckoutFailure(failure),
      (order) {
        emit(UserCartState(completedOrder: order));
      },
    );
  }

  void _handleCheckoutFailure(Failure failure) {
    if (failure is InsufficientStockFailure) {
      final updated = <CartItemEntity>[];
      for (final item in state.items) {
        if (item.slotId == failure.slotId) {
          if (failure.availableStock > 0) {
            updated.add(item.copyWith(
              quantity: failure.availableStock,
              maxAvailableStock: failure.availableStock,
            ));
          }
        } else {
          updated.add(item);
        }
      }
      emit(state.copyWith(
        items: updated,
        clearMachine: updated.isEmpty,
        isProcessingCheckout: false,
        clearPendingOrderId: true,
        errorMessage: failure.message,
        outOfStockMedicineQuery: failure.medicineName,
      ));
      return;
    }

    if (failure is PriceChangedFailure) {
      final updated = state.items.map((item) {
        if (item.slotId != failure.slotId) return item;
        return item.copyWith(price: failure.newPrice);
      }).toList();

      emit(state.copyWith(
        items: updated,
        isProcessingCheckout: false,
        clearPendingOrderId: true,
        errorMessage: failure.message,
        priceUpdatedNotice: true,
      ));
      return;
    }

    // Network/Timeout keeps pendingOrderId intact so safe retry is idempotent!
    emit(state.copyWith(
      isProcessingCheckout: false,
      errorMessage: failure.message,
    ));
  }
}