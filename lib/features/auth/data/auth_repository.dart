import 'package:dio/dio.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/validators.dart';
import 'models/user_model.dart';

abstract class AuthRepository {
  /// Envoie un code OTP par SMS au numéro (déjà normalisé en E.164).
  Future<Result<void>> requestOtp(String phoneE164);

  /// Vérifie le code reçu par SMS et retourne l'utilisateur connecté.
  Future<Result<UserModel>> verifyOtp({required String phoneE164, required String code});

  Future<Result<UserModel>> loginWithEmail({required String email, required String password});

  Future<Result<UserModel>> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phoneE164,
  });

  Future<Result<UserModel>> fetchCurrentUser();

  Future<void> logout();
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dio, this._secureStorage);

  final Dio _dio;
  final SecureStorageService _secureStorage;

  @override
  Future<Result<void>> requestOtp(String phoneE164) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      return const Success(null);
    }
    try {
      await _dio.post('/auth/otp/request', data: {'phone': phoneE164});
      return const Success(null);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserModel>> verifyOtp({required String phoneE164, required String code}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (code != '1234') {
        return const Error(ValidationFailure('Code incorrect, veuillez réessayer.'));
      }
      final user = UserModel(id: 'u_mock_1', fullName: 'Client Pressing', phone: phoneE164);
      await _persistSession(token: 'mock-token', user: user);
      return Success(user);
    }
    try {
      final response = await _dio.post(
        '/auth/otp/verify',
        data: {'phone': phoneE164, 'code': code},
      );
      final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
      await _persistSession(token: response.data['token'] as String, user: user);
      return Success(user);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserModel>> loginWithEmail({required String email, required String password}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      final user = UserModel(id: 'u_mock_1', fullName: 'Client Pressing', email: email, phone: '+2250707123456');
      await _persistSession(token: 'mock-token', user: user);
      return Success(user);
    }
    try {
      final response = await _dio.post('/auth/login', data: {'email': email, 'password': password});
      final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
      await _persistSession(token: response.data['token'] as String, user: user);
      return Success(user);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserModel>> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phoneE164,
  }) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 700));
      final user = UserModel(id: 'u_mock_1', fullName: fullName, email: email, phone: phoneE164);
      await _persistSession(token: 'mock-token', user: user);
      return Success(user);
    }
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {'full_name': fullName, 'email': email, 'password': password, 'phone': phoneE164},
      );
      final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
      await _persistSession(token: response.data['token'] as String, user: user);
      return Success(user);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserModel>> fetchCurrentUser() async {
    final token = await _secureStorage.readToken();
    if (token == null) return const Error(UnauthorizedFailure());

    if (Env.useMockData) {
      return const Success(
        UserModel(id: 'u_mock_1', fullName: 'Client Pressing', phone: '+2250707123456'),
      );
    }
    try {
      final response = await _dio.get('/auth/me');
      return Success(UserModel.fromJson(response.data['user'] as Map<String, dynamic>));
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<void> logout() async {
    if (!Env.useMockData) {
      try {
        await _dio.post('/auth/logout');
      } catch (_) {
        // La déconnexion locale doit réussir même si l'appel réseau échoue.
      }
    }
    await _secureStorage.clear();
  }

  Future<void> _persistSession({required String token, required UserModel user}) async {
    await _secureStorage.saveToken(token);
  }
}

/// Permet à `AuthValidators` (voir [AppValidators]) de rester la seule
/// source de vérité pour la normalisation des numéros ivoiriens.
String normalizePhone(String input) => AppValidators.toE164(input);
