import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_article.freezed.dart';
part 'order_article.g.dart';

/// Article ajouté à une commande : soit issu du catalogue, soit saisi
/// librement via l'option "Autre".
@freezed
abstract class OrderArticle with _$OrderArticle {
  const factory OrderArticle({
    required String name,
    required int quantity,
    required int unitPrice,
    String? catalogItemId,
    String? note,
  }) = _OrderArticle;

  factory OrderArticle.fromJson(Map<String, dynamic> json) => _$OrderArticleFromJson(json);
}

extension OrderArticleX on OrderArticle {
  int get subtotal => quantity * unitPrice;
}
