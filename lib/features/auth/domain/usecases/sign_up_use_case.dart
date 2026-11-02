import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/entities/user_entity.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';

class SignUpUseCase extends BaseUseCase<UserEntity, SignUpParams> {
  AuthRepository authRepository;
  SignUpUseCase(this.authRepository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) {
    return authRepository.signUp(
      email: params.email,
      password: params.password,
      firstName: params.firstName,
      lastName: params.lastName,
      phone: params.phone,
      age: params.age,
    );
  }
}

class SignUpParams extends Equatable {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  final int age;

  const SignUpParams({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.age,
  });

  @override
  List<Object?> get props => [email, password, firstName, lastName, phone, age];
}
