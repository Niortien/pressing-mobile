import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

/// Ajoute le token Sanctum sur chaque requête et déclenche une déconnexion
/// automatique si l'API répond 401 (token expiré/révoqué).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secureStorage, {this.onUnauthorized});

  final SecureStorageService _secureStorage;
  final Future<void> Function()? onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _secureStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _secureStorage.clear();
      await onUnauthorized?.call();
    }
    handler.next(err);
  }
}
