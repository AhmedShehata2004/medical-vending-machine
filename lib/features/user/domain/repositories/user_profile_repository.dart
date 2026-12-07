import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class UserProfileRepository {
  Future<Either<Failure, String>> uploadProfilePhoto(
    ImageUploadPayload payload,
  );

  Future<Either<Failure, UserEntity>> updateUserProfile(UserEntity updatedUser);

  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}