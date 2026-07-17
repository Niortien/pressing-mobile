/// Configuration d'environnement de l'application.
///
/// Les valeurs par défaut pointent vers un backend Laravel local. En build
/// réel, on les surcharge via `--dart-define` :
/// `flutter run --dart-define=API_BASE_URL=https://api.pressing-cocody.ci/api`
abstract final class Env {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.pressing-cocody.ci/api',
  );

  /// Hôte WebSocket (Soketi / Pusher) pour Laravel Echo.
  static const String reverbHost = String.fromEnvironment(
    'REVERB_HOST',
    defaultValue: 'ws.pressing-cocody.ci',
  );

  static const int reverbPort = int.fromEnvironment('REVERB_PORT', defaultValue: 443);

  static const String pusherKey = String.fromEnvironment(
    'PUSHER_APP_KEY',
    defaultValue: 'pressing-key',
  );

  static const String pusherCluster = String.fromEnvironment(
    'PUSHER_CLUSTER',
    defaultValue: 'eu',
  );

  static const bool useTls = bool.fromEnvironment('REVERB_TLS', defaultValue: true);

  /// Active les données mockées locales tant que le backend n'est pas branché.
  static const bool useMockData = bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);
}
