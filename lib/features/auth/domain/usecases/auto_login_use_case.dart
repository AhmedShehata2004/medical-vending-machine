import 'package:dartz/dartz.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';
import 'package:my_medical_vending_machine/core/usecases/use_Case.dart';
import 'package:my_medical_vending_machine/features/auth/domain/entities/user_entity.dart';
import 'package:my_medical_vending_machine/features/auth/domain/repositories/auth_repo.dart';


class AutoLoginUseCase extends BaseUseCase<UserEntity?, NoParams> {
  // nullable UserEntity is used here because the user might not be logged in,
// so the autoLogin method can return null if there is no logged-in user.
  final AuthRepository repository;

  AutoLoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) {
    return repository.autoLogin();
  }
}
