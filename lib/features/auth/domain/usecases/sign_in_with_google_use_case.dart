import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/entities/user_entity.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';

class SignInWithGoogleUseCase extends BaseUseCase<UserEntity,NoParams> {
  final AuthRepository repository;

  SignInWithGoogleUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) {
    return repository.signInWithGoogle();
  }
  
}