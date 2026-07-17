import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/models/address.dart';
import 'order_article.dart';
import 'order_enums.dart';
import 'order_timeline_event.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
abstract class Order with _$Order {
  const factory Order({
    required String id,
    required String code,
    required OrderStatus status,
    required List<ServiceType> services,
    required List<OrderArticle> articles,
    required int totalPrice,
    required DateTime createdAt,
    DateTime? estimatedReadyAt,
    required CollectionMethod collectionMethod,
    required DeliveryMethod deliveryMethod,
    Address? address,
    String? timeSlot,
    String? specialInstructions,
    @Default([]) List<String> photoUrls,
    PaymentMethod? paymentMethod,
    @Default(false) bool paid,
    @Default([]) List<OrderTimelineEvent> timeline,
    int? rating,
    String? review,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

extension OrderX on Order {
  bool get isActive => status != OrderStatus.livre;

  OrderTimelineEvent? get lastEvent => timeline.isEmpty ? null : timeline.last;
}
