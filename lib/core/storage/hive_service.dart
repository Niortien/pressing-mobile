import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../config/app_constants.dart';

/// Initialise Hive et expose les boîtes utilisées pour le cache hors-ligne.
///
/// On stocke volontairement des `Map<String, dynamic>` (JSON brut) plutôt que
/// des TypeAdapters générés : les modèles restent la source de vérité côté
/// API (freezed/json_serializable), Hive ne sert que de cache de secours.
class HiveService {
  late final Box<dynamic> ordersBox;
  late final Box<dynamic> notificationsBox;
  late final Box<dynamic> settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    ordersBox = await Hive.openBox(AppConstants.hiveOrdersBox);
    notificationsBox = await Hive.openBox(AppConstants.hiveNotificationsBox);
    settingsBox = await Hive.openBox(AppConstants.hiveSettingsBox);
  }
}
