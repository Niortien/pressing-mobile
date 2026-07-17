abstract final class AppConstants {
  static const String appName = 'Pressing Cocody';
  static const String secureStorageTokenKey = 'auth_token';
  static const String secureStorageRefreshTokenKey = 'auth_refresh_token';
  static const String hiveOrdersBox = 'orders_cache';
  static const String hiveNotificationsBox = 'notifications_cache';
  static const String hiveSettingsBox = 'settings';
  static const String prefOnboardingSeenKey = 'onboarding_seen';

  static const Duration trackingPollingInterval = Duration(seconds: 20);
  static const Duration otpResendCooldown = Duration(seconds: 60);

  /// Numéro WhatsApp / support de la boutique (format international sans +).
  static const String supportPhoneDisplay = '+225 07 07 12 34 56';
  static const String supportWhatsApp = '2250707123456';
  static const String boutiqueAdresse = 'Cocody Angré, 8ème Tranche, Abidjan';
}
