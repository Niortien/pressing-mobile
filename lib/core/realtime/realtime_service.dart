import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_constants.dart';
import '../config/env.dart';

/// État de la connexion temps réel, affiché discrètement dans l'UI
/// (ex. petit indicateur sur l'écran de suivi).
enum RealtimeConnectionState { connecting, live, polling, offline }

/// Souscription active à un canal temps réel : flux d'événements métier
/// + flux d'état de connexion, avec repli automatique sur du polling HTTP.
class RealtimeChannelSubscription {
  RealtimeChannelSubscription._({
    required String channelName,
    required String eventName,
    required Future<Map<String, dynamic>?> Function() pollFallback,
  }) : _eventsController = StreamController<Map<String, dynamic>>.broadcast(),
       _stateController = StreamController<RealtimeConnectionState>.broadcast() {
    _connect(channelName: channelName, eventName: eventName, pollFallback: pollFallback);
  }

  final StreamController<Map<String, dynamic>> _eventsController;
  final StreamController<RealtimeConnectionState> _stateController;

  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  Timer? _pollingTimer;
  bool _closed = false;

  Stream<Map<String, dynamic>> get events => _eventsController.stream;
  Stream<RealtimeConnectionState> get connectionState => _stateController.stream;

  void _startPolling(Future<Map<String, dynamic>?> Function() pollFallback) {
    if (_closed) return;
    _stateController.add(RealtimeConnectionState.polling);
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(AppConstants.trackingPollingInterval, (_) async {
      final data = await pollFallback();
      if (data != null && !_closed) _eventsController.add(data);
    });
  }

  void _connect({
    required String channelName,
    required String eventName,
    required Future<Map<String, dynamic>?> Function() pollFallback,
  }) {
    if (_closed) return;
    _stateController.add(RealtimeConnectionState.connecting);

    final scheme = Env.useTls ? 'wss' : 'ws';
    final uri = Uri.parse(
      '$scheme://${Env.reverbHost}:${Env.reverbPort}/app/${Env.pusherKey}'
      '?protocol=7&client=flutter&version=1.0&flash=false',
    );

    try {
      _channel = WebSocketChannel.connect(uri);
    } catch (_) {
      _startPolling(pollFallback);
      return;
    }

    _wsSubscription = _channel!.stream.listen(
      (raw) {
        final message = jsonDecode(raw as String) as Map<String, dynamic>;
        final event = message['event'] as String?;

        if (event == 'pusher:connection_established') {
          _stateController.add(RealtimeConnectionState.live);
          _pollingTimer?.cancel();
          _channel?.sink.add(
            jsonEncode({
              'event': 'pusher:subscribe',
              'data': {'channel': channelName},
            }),
          );
          return;
        }

        if (event == eventName && message['channel'] == channelName) {
          final payload = message['data'];
          final decoded = payload is String
              ? jsonDecode(payload) as Map<String, dynamic>
              : payload as Map<String, dynamic>;
          if (!_closed) _eventsController.add(decoded);
        }
      },
      onError: (_) => _startPolling(pollFallback),
      onDone: () {
        if (!_closed) _startPolling(pollFallback);
      },
      cancelOnError: true,
    );
  }

  void cancel() {
    _closed = true;
    _pollingTimer?.cancel();
    _wsSubscription?.cancel();
    _channel?.sink.close();
    _eventsController.close();
    _stateController.close();
  }
}

/// Client minimal, compatible protocole Pusher/Soketi (utilisé par Laravel
/// Echo côté backend), construit au-dessus d'un WebSocket brut — évite la
/// dépendance lourde `pusher_channels_flutter` tout en restant interchangeable.
///
/// Repli automatique sur du polling HTTP si la connexion WebSocket échoue ou
/// se coupe — indispensable vu la qualité variable de la 3G/4G à Abidjan.
class RealtimeService {
  RealtimeChannelSubscription subscribe({
    required String channelName,
    required String eventName,
    required Future<Map<String, dynamic>?> Function() pollFallback,
  }) {
    return RealtimeChannelSubscription._(
      channelName: channelName,
      eventName: eventName,
      pollFallback: pollFallback,
    );
  }
}
