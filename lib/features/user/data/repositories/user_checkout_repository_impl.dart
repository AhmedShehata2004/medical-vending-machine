import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/features/user/data/datasource/user_remote_data_source.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/network_info.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/user_machine_entity.dart';
import '../../domain/entities/user_order_entity.dart';
import '../../domain/repositories/user_checkout_repository.dart';

class UserCheckoutRepositoryImpl implements UserCheckoutRepository {
  final UserRemoteDataSource remoteDataSource;

  UserCheckoutRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserOrderEntity>> processAtomicCheckout({
    required String idempotencyOrderId,
    required UserEntity user,
    required UserMachineEntity machine,
    required List<CartItemEntity> items,
    required String paymentMethod,
    required String cardNumberMasked,
  }) async {
    if (!await sl<NetworkInfo>().isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final order = await remoteDataSource
          .processAtomicCheckout(
            idempotencyOrderId: idempotencyOrderId,
            user: user,
            machine: machine,
            items: items,
            paymentMethod: paymentMethod,
            cardNumberMasked: cardNumberMasked,
          )
          .timeout(const Duration(seconds: 15));
      return Right(order);
    } on InsufficientStockException catch (e) {
      return Left(
        InsufficientStockFailure(
          slotId: e.slotId,
          medicineName: e.medicineName,
          availableStock: e.availableStock,
          message: e.message,
        ),
      );
    } on PriceChangedException catch (e) {
      return Left(
        PriceChangedFailure(
          slotId: e.slotId,
          medicineName: e.medicineName,
          oldPrice: e.oldPrice,
          newPrice: e.newPrice,
          message: e.message,
        ),
      );
    } on MachineUnavailableException catch (e) {
      return Left(MachineUnavailableFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on SocketException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(
        NetworkFailure('الإنترنت ضعيف جداً، يمكنك إعادة المحاولة بأمان دون تكرار الطلب'),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'network-request-failed') {
        return const Left(NetworkFailure());
      }
      return Left(ServerFailure(e.message ?? 'فشل إتمام الطلب، حاول مرة أخرى'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<UserOrderEntity>> watchUserOrders(String userId) {
    return remoteDataSource.watchUserOrders(userId);
  }

  @override
  Future<SavedUserCart> fetchUserCart(String userId) async {
    try {
      return await remoteDataSource.fetchUserCart(userId);
    } catch (_) {
      return const SavedUserCart();
    }
  }

  @override
  Future<void> saveUserCart({
    required String userId,
    required UserMachineEntity? machine,
    required List<CartItemEntity> items,
  }) async {
    try {
      await remoteDataSource.saveUserCart(
        userId: userId,
        machine: machine,
        items: items,
      );
    } catch (_) {
      // Offline Firestore cache queues writes automatically when supported;
      // ignore transient errors so cart UI remains responsive.
    }
  }
}