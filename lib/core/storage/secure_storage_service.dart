import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_constants.dart';

/// Accès unique au stockage sécurisé (token Sanctum, refresh token).
class SecureStorageService {
  SecureStorageService()
    : _storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) => _storage.write(key: AppConstants.secureStorageTokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: AppConstants.secureStorageTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppConstants.secureStorageRefreshTokenKey, value: token);

  Future<String?> readRefreshToken() => _storage.read(key: AppConstants.secureStorageRefreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: AppConstants.secureStorageTokenKey);
    await _storage.delete(key: AppConstants.secureStorageRefreshTokenKey);
  }
}
