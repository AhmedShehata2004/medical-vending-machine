import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';
import 'user_profile_state.dart';

class UserProfileCubit extends Cubit<UserProfileState> {
  final UserProfileRepository repository;

  UserProfileCubit({
    required this.repository,
    required UserEntity initialUser,
  }) : super(UserProfileLoaded(user: initialUser));

  UserEntity get currentUser {
    final s = state;
    if (s is UserProfileLoaded) return s.user;
    if (s is UserProfileUpdating) return s.user;
    if (s is UserProfileSuccess) return s.user;
    if (s is UserProfileError) return s.user;
    throw StateError('Unexpected profile state');
  }

  Future<void> uploadAndSavePhoto(ImageUploadPayload payload) async {
    final user = currentUser;
    emit(UserProfileUpdating(user: user, label: 'جاري رفع الصورة الشخصية...'));

    final uploadResult = await repository.uploadProfilePhoto(payload);
    if (isClosed) return;

    await uploadResult.fold(
      (failure) async {
        emit(UserProfileError(user: user, message: failure.message));
        emit(UserProfileLoaded(user: user));
      },
      (httpsUrl) async {
        final updated = user.copyWith(photoUrl: httpsUrl);
        await saveProfile(updated, successMessage: 'تم تحديث الصورة الشخصية');
      },
    );
  }

  Future<void> removePhoto() async {
    final updated = currentUser.copyWith(photoUrl: '');
    await saveProfile(updated, successMessage: 'تمت إزالة الصورة الشخصية');
  }

  Future<void> saveProfile(
    UserEntity updatedUser, {
    String successMessage = 'تم حفظ بيانات الحساب بنجاح',
  }) async {
    final previous = currentUser;
    emit(UserProfileUpdating(user: previous, label: 'جاري حفظ التعديلات...'));

    final result = await repository.updateUserProfile(updatedUser);
    if (isClosed) return;

    result.fold(
      (failure) {
        emit(UserProfileError(user: previous, message: failure.message));
        emit(UserProfileLoaded(user: previous));
      },
      (saved) {
        emit(UserProfileSuccess(user: saved, message: successMessage));
        emit(UserProfileLoaded(user: saved));
      },
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    emit(UserProfileUpdating(user: user, label: 'جاري تحديث كلمة المرور...'));

    final result = await repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (isClosed) return;

    result.fold(
      (failure) {
        emit(UserProfileError(user: user, message: failure.message));
        emit(UserProfileLoaded(user: user));
      },
      (_) {
        emit(
          UserProfileSuccess(
            user: user,
            message: 'تم تغيير كلمة المرور بنجاح',
          ),
        );
        emit(UserProfileLoaded(user: user));
      },
    );
  }
}