import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../config/env.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

/// Fabrique un client [Dio] pré-configuré pour l'API Laravel (auth Sanctum,
/// logs en debug, timeouts raisonnables pour la 3G/4G ivoirienne).
class DioClient {
  DioClient(this._secureStorage, {this.onUnauthorized});

  final SecureStorageService _secureStorage;
  final Future<void> Function()? onUnauthorized;

  Dio build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: const {'Accept': 'application/json'},
        contentType: 'application/json',
      ),
    );

    dio.interceptors.add(AuthInterceptor(_secureStorage, onUnauthorized: onUnauthorized));

    assert(() {
      dio.interceptors.add(
        PrettyDioLogger(requestBody: true, responseBody: true, error: true, compact: true),
      );
      return true;
    }());

    return dio;
  }
}
