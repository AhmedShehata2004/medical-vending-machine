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