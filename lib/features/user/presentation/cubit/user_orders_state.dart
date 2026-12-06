import 'package:equatable/equatable.dart';
import '../../domain/entities/user_order_entity.dart';

abstract class UserOrdersState extends Equatable {
  const UserOrdersState();

  @override
  List<Object?> get props => [];
}

class UserOrdersInitial extends UserOrdersState {
  const UserOrdersInitial();
}

class UserOrdersLoading extends UserOrdersState {
  const UserOrdersLoading();
}

class UserOrdersLoaded extends UserOrdersState {
  final List<UserOrderEntity> orders;

  const UserOrdersLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class UserOrdersError extends UserOrdersState {
  final String message;

  const UserOrdersError({required this.message});

  @override
  List<Object?> get props => [message];
}