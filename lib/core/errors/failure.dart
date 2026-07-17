/// Erreurs métier normalisées, indépendantes de la source (Dio, cache, etc.).
sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Vérifiez votre connexion internet.']);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Une erreur est survenue côté serveur.', this.statusCode]);

  final int? statusCode;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Session expirée, veuillez vous reconnecter.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, [this.fieldErrors = const {}]);

  final Map<String, List<String>> fieldErrors;
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = "Impossible de charger les données locales."]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue.']);
}
