class ServerException implements Exception {
  final String message;
  const ServerException({required this.message});
}

class AuthException implements Exception {
  final String message;
  const AuthException({required this.message});
}

class RollbackException implements Exception {
  final String message;
  const RollbackException({required this.message});
}

class PermissionException implements Exception {
  final String message;
  const PermissionException({required this.message});
}

class ImageUploadException implements Exception {
  final String message;
  const ImageUploadException({required this.message});
}

class ValidationException implements Exception {
  final String message;
  const ValidationException({required this.message});
}

class InsufficientStockException implements Exception {
  final String slotId;
  final String medicineName;
  final int availableStock;
  final String message;

  const InsufficientStockException({
    required this.slotId,
    required this.medicineName,
    required this.availableStock,
    required this.message,
  });
}

class PriceChangedException implements Exception {
  final String slotId;
  final String medicineName;
  final double oldPrice;
  final double newPrice;
  final String message;

  const PriceChangedException({
    required this.slotId,
    required this.medicineName,
    required this.oldPrice,
    required this.newPrice,
    required this.message,
  });
}

class MachineUnavailableException implements Exception {
  final String message;
  const MachineUnavailableException({
    this.message = 'هذه الماكينة تحت الصيانة أو غير متاحة حالياً',
  });
}