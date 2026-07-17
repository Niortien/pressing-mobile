import 'package:dio/dio.dart';
import '../errors/failure.dart';

/// Traduit une [DioException] en [Failure] métier exploitable par l'UI.
Failure mapDioExceptionToFailure(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badCertificate:
      return const NetworkFailure('Connexion sécurisée impossible.');
    case DioExceptionType.cancel:
      return const UnknownFailure('Requête annulée.');
    case DioExceptionType.badResponse:
      return _mapStatusCode(exception);
    case DioExceptionType.unknown:
      return const NetworkFailure();
  }
}

Failure _mapStatusCode(DioException exception) {
  final statusCode = exception.response?.statusCode;
  final body = exception.response?.data;

  if (statusCode == 401) return const UnauthorizedFailure();

  if (statusCode == 422 && body is Map) {
    final errors = body['errors'];
    if (errors is Map) {
      final fieldErrors = errors.map<String, List<String>>(
        (key, value) => MapEntry(key.toString(), List<String>.from(value as List)),
      );
      final message = body['message']?.toString() ?? 'Données invalides.';
      return ValidationFailure(message, fieldErrors);
    }
    return ValidationFailure(body['message']?.toString() ?? 'Données invalides.');
  }

  if (statusCode != null && statusCode >= 500) {
    return ServerFailure('Le serveur est momentanément indisponible.', statusCode);
  }

  final message = (body is Map ? body['message']?.toString() : null) ?? 'Une erreur est survenue.';
  return ServerFailure(message, statusCode);
}
