  import 'package:flutter_secure_storage/flutter_secure_storage.dart';
  class SecureStorageService {
    final FlutterSecureStorage _storage;

    SecureStorageService({FlutterSecureStorage? storage})
        : _storage = storage ?? const FlutterSecureStorage();

    static const String _keyRememberMe = 'REMEMBER_ME';

    Future<void> setRememberMe(bool value) async {
      await _storage.write(key: _keyRememberMe, value: value.toString());
    }

    Future<bool> getRememberMe() async {
      final value = await _storage.read(key: _keyRememberMe);
      return value == 'true';
    }

    Future<void> clearAll() async {
      await _storage.deleteAll();
    }
  }
