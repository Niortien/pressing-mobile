import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_item.freezed.dart';
part 'catalog_item.g.dart';

/// Article prédéfini du catalogue (chemise, costume, drap...) servant de
/// base à l'estimation de prix. `unitPrice` est en FCFA.
@freezed
abstract class CatalogItem with _$CatalogItem {
  const factory CatalogItem({
    required String id,
    required String name,
    required String category,
    required int unitPrice,
    String? iconName,
  }) = _CatalogItem;

  factory CatalogItem.fromJson(Map<String, dynamic> json) => _$CatalogItemFromJson(json);
}
