import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/cart_item_entity.dart';
import '../entities/user_machine_entity.dart';
import '../entities/user_order_entity.dart';

abstract class UserCheckoutRepository {
  Future<Either<Failure, UserOrderEntity>> processAtomicCheckout({
    required String idempotencyOrderId,
    required UserEntity user,
    required UserMachineEntity machine,
    required List<CartItemEntity> items,
    required String paymentMethod,
    required String cardNumberMasked,
  });

  Stream<List<UserOrderEntity>> watchUserOrders(String userId);
}