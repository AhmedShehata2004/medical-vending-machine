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
