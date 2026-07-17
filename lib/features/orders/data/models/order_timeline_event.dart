import 'package:freezed_annotation/freezed_annotation.dart';
import 'order_enums.dart';

part 'order_timeline_event.freezed.dart';
part 'order_timeline_event.g.dart';

@freezed
abstract class OrderTimelineEvent with _$OrderTimelineEvent {
  const factory OrderTimelineEvent({
    required OrderStatus status,
    required DateTime timestamp,
    String? note,
  }) = _OrderTimelineEvent;

  factory OrderTimelineEvent.fromJson(Map<String, dynamic> json) =>
      _$OrderTimelineEventFromJson(json);
}
