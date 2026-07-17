import 'package:freezed_annotation/freezed_annotation.dart';

part 'address.freezed.dart';
part 'address.g.dart';

/// Adresse enregistrée par le client (domicile, bureau...) pour la collecte
/// ou la livraison à domicile.
@freezed
abstract class Address with _$Address {
  const factory Address({
    required String id,
    required String label,
    required String commune,
    required String quartier,
    String? indications,
    double? latitude,
    double? longitude,
    @Default(false) bool isDefault,
  }) = _Address;

  factory Address.fromJson(Map<String, dynamic> json) => _$AddressFromJson(json);
}
