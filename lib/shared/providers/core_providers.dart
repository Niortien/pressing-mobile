import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../../core/realtime/realtime_service.dart';
import '../../core/storage/hive_service.dart';
import '../../core/storage/secure_storage_service.dart';

/// Fournisseurs transverses (injection de dépendances) partagés par toutes
/// les features. `hiveServiceProvider` est surchargé dans `main.dart` une
/// fois `HiveService.init()` terminé (voir ProviderScope overrides).
final secureStorageProvider = Provider<SecureStorageService>((ref) => SecureStorageService());

final hiveServiceProvider = Provider<HiveService>(
  (ref) => throw UnimplementedError('hiveServiceProvider doit être surchargé dans main.dart'),
);

final dioProvider = Provider<Dio>((ref) {
  final client = DioClient(
    ref.read(secureStorageProvider),
    onUnauthorized: () async {
      // Le AuthController (lu paresseusement pour éviter un cycle de provider)
      // se charge de vider son état et de rediriger vers l'écran de connexion.
      ref.read(_unauthorizedNotifierProvider.notifier).state++;
    },
  );
  return client.build();
});

/// Compteur incrémenté à chaque 401 : le router observe cette valeur pour
/// rediriger vers l'écran de connexion sans coupler directement Dio au router.
final _unauthorizedNotifierProvider = StateProvider<int>((ref) => 0);
final unauthorizedEventProvider = Provider<int>((ref) => ref.watch(_unauthorizedNotifierProvider));

final realtimeServiceProvider = Provider<RealtimeService>((ref) => RealtimeService());
