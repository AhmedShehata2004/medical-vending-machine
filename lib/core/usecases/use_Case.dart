import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:my_medical_vending_machine/core/errors/failure.dart';

abstract class BaseUseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
