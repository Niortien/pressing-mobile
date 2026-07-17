import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum ServiceType { lavage, repassage, nettoyageASec, detachage }

extension ServiceTypeX on ServiceType {
  String get label => switch (this) {
    ServiceType.lavage => 'Lavage',
    ServiceType.repassage => 'Repassage',
    ServiceType.nettoyageASec => 'Nettoyage à sec',
    ServiceType.detachage => 'Détachage',
  };

  String get description => switch (this) {
    ServiceType.lavage => 'Lavage en machine avec adoucissant',
    ServiceType.repassage => 'Repassage soigné, plis nets',
    ServiceType.nettoyageASec => 'Pour costumes, robes et tissus délicats',
    ServiceType.detachage => 'Traitement des taches tenaces',
  };

  IconData get icon => switch (this) {
    ServiceType.lavage => Icons.local_laundry_service_outlined,
    ServiceType.repassage => Icons.iron_outlined,
    ServiceType.nettoyageASec => Icons.dry_cleaning_outlined,
    ServiceType.detachage => Icons.cleaning_services_outlined,
  };
}

/// Étapes de la timeline de suivi, dans l'ordre chronologique.
enum OrderStatus { recu, lavage, sechage, repassage, controleQualite, pret, livre }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.recu => 'Reçu',
    OrderStatus.lavage => 'En cours de lavage',
    OrderStatus.sechage => 'Séchage',
    OrderStatus.repassage => 'Repassage / Finition',
    OrderStatus.controleQualite => 'Contrôle qualité',
    OrderStatus.pret => 'Prêt',
    OrderStatus.livre => 'Livré / Récupéré',
  };

  String get shortLabel => switch (this) {
    OrderStatus.recu => 'Reçu',
    OrderStatus.lavage => 'Lavage',
    OrderStatus.sechage => 'Séchage',
    OrderStatus.repassage => 'Repassage',
    OrderStatus.controleQualite => 'Contrôle',
    OrderStatus.pret => 'Prêt',
    OrderStatus.livre => 'Livré',
  };

  IconData get icon => switch (this) {
    OrderStatus.recu => Icons.inventory_2_outlined,
    OrderStatus.lavage => Icons.local_laundry_service_outlined,
    OrderStatus.sechage => Icons.air_rounded,
    OrderStatus.repassage => Icons.iron_outlined,
    OrderStatus.controleQualite => Icons.fact_check_outlined,
    OrderStatus.pret => Icons.check_circle_outline_rounded,
    OrderStatus.livre => Icons.home_outlined,
  };

  Color get color => switch (this) {
    OrderStatus.recu => AppColors.statusReceived,
    OrderStatus.lavage => AppColors.statusWashing,
    OrderStatus.sechage => AppColors.statusDrying,
    OrderStatus.repassage => AppColors.statusIroning,
    OrderStatus.controleQualite => AppColors.statusQuality,
    OrderStatus.pret => AppColors.statusReady,
    OrderStatus.livre => AppColors.statusDelivered,
  };

  int get step => OrderStatus.values.indexOf(this);

  bool get isFinal => this == OrderStatus.livre;
  bool get isReady => this == OrderStatus.pret;
}

enum CollectionMethod { boutique, domicile }

extension CollectionMethodX on CollectionMethod {
  String get label => this == CollectionMethod.boutique ? 'Dépôt en boutique' : 'Collecte à domicile';
  IconData get icon => this == CollectionMethod.boutique ? Icons.storefront_outlined : Icons.home_outlined;
}

enum DeliveryMethod { boutique, domicile }

extension DeliveryMethodX on DeliveryMethod {
  String get label => this == DeliveryMethod.boutique ? 'Retrait en boutique' : 'Livraison à domicile';
  IconData get icon =>
      this == DeliveryMethod.boutique ? Icons.storefront_outlined : Icons.delivery_dining_outlined;
}

enum PaymentMethod { orangeMoney, mtnMoney, wave, moovMoney, especesComptoir }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.orangeMoney => 'Orange Money',
    PaymentMethod.mtnMoney => 'MTN Money',
    PaymentMethod.wave => 'Wave',
    PaymentMethod.moovMoney => 'Moov Money',
    PaymentMethod.especesComptoir => 'Espèces / au comptoir',
  };

  Color get brandColor => switch (this) {
    PaymentMethod.orangeMoney => const Color(0xFFFF6600),
    PaymentMethod.mtnMoney => const Color(0xFFFFCB05),
    PaymentMethod.wave => const Color(0xFF1DC8CE),
    PaymentMethod.moovMoney => const Color(0xFF0072BC),
    PaymentMethod.especesComptoir => AppColors.tealPrimary,
  };

  bool get isMobileMoney => this != PaymentMethod.especesComptoir;
}
