import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_order_entity.dart';
import '../../domain/repositories/user_checkout_repository.dart';
import 'user_orders_state.dart';

class UserOrdersCubit extends Cubit<UserOrdersState> {
  final UserCheckoutRepository checkoutRepository;
  StreamSubscription<List<UserOrderEntity>>? _ordersSub;

  UserOrdersCubit({required this.checkoutRepository})
      : super(const UserOrdersInitial());

  void watchOrders(String userId) {
    _ordersSub?.cancel();
    emit(const UserOrdersLoading());

    _ordersSub = checkoutRepository.watchUserOrders(userId).listen(
      (orders) {
        if (!isClosed) emit(UserOrdersLoaded(orders: orders));
      },
      onError: (e) {
        if (!isClosed) {
          emit(UserOrdersError(message: 'تعذر تحميل سجل الطلبات: $e'));
        }
      },
    );
  }

  @override
  Future<void> close() {
    _ordersSub?.cancel();
    return super.close();
  }
}