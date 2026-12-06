import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تعذر الاتصال بالإنترنت، يرجى التحقق من الشبكة']);
}

class UserNotFoundFailure extends Failure {
  const UserNotFoundFailure([super.message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة']);
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure([super.message = 'هذا البريد الإلكتروني مسجل بالفعل']);
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure([super.message = 'كلمة المرور ضعيفة للغاية']);
}

class UserDisabledFailure extends Failure {
  const UserDisabledFailure([super.message = 'تم تعطيل هذا الحساب من قبل الإدارة']);
}

class RollbackFailure extends Failure {
  const RollbackFailure([super.message = 'حدث خطأ أثناء إعداد الحساب، يرجى إعادة المحاولة']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'ليس لديك صلاحية لتنفيذ هذا الإجراء']);
}

class ImageUploadFailure extends Failure {
  const ImageUploadFailure([super.message = 'تعذر رفع الصورة، يرجى المحاولة مرة أخرى']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class InsufficientStockFailure extends Failure {
  final String slotId;
  final String medicineName;
  final int availableStock;

  const InsufficientStockFailure({
    required this.slotId,
    required this.medicineName,
    required this.availableStock,
    required String message,
  }) : super(message);

  @override
  List<Object> get props => [message, slotId, medicineName, availableStock];
}

class PriceChangedFailure extends Failure {
  final String slotId;
  final String medicineName;
  final double oldPrice;
  final double newPrice;

  const PriceChangedFailure({
    required this.slotId,
    required this.medicineName,
    required this.oldPrice,
    required this.newPrice,
    required String message,
  }) : super(message);

  @override
  List<Object> get props => [message, slotId, medicineName, oldPrice, newPrice];
}

class MachineUnavailableFailure extends Failure {
  const MachineUnavailableFailure([
    super.message = 'هذه الماكينة غير متاحة حالياً، يرجى اختيار ماكينة أخرى',
  ]);
}