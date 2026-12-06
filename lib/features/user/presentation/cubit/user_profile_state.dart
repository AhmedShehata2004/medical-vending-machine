import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class UserProfileState extends Equatable {
  const UserProfileState();

  @override
  List<Object?> get props => [];
}

class UserProfileLoaded extends UserProfileState {
  final UserEntity user;

  const UserProfileLoaded({required this.user});

  @override
  List<Object?> get props => [user];
}

class UserProfileUpdating extends UserProfileState {
  final UserEntity user;
  final String label;

  const UserProfileUpdating({
    required this.user,
    required this.label,
  });

  @override
  List<Object?> get props => [user, label];
}

class UserProfileSuccess extends UserProfileState {
  final UserEntity user;
  final String message;

  const UserProfileSuccess({
    required this.user,
    required this.message,
  });

  @override
  List<Object?> get props => [user, message];
}

class UserProfileError extends UserProfileState {
  final UserEntity user;
  final String message;

  const UserProfileError({
    required this.user,
    required this.message,
  });

  @override
  List<Object?> get props => [user, message];
}