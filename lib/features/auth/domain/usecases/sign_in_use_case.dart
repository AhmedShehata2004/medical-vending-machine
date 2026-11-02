import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/entities/user_entity.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';

class SignInUseCase extends BaseUseCase <UserEntity, SignInParams> {
  AuthRepository authRepository;
  SignInUseCase(this.authRepository);
  @override
  Future<Either<Failure, UserEntity>> call(SignInParams params) async {
    return authRepository.signIn(
      email: params.email,
      password: params.password,
      rememberMe: params.rememberMe,
    );
  }
}

class   SignInParams extends Equatable {
  final String email;
  final String password;
  final bool rememberMe;

 const SignInParams({
    required this.email,
    required this.password,
    required this.rememberMe,
  });
  @override
  List<Object?> get props => [email, password, rememberMe];
}