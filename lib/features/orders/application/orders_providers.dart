import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/core_providers.dart';
import '../data/catalog_data.dart';
import '../data/models/catalog_item.dart';
import '../data/models/order.dart';
import '../data/orders_repository.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepositoryImpl(ref.watch(dioProvider)),
);

final catalogProvider = Provider<List<CatalogItem>>((ref) => kCatalogItems);

/// Liste complète des commandes du client (actives + historique), rafraîchie
/// via `ref.invalidate(ordersListProvider)` après création/mise à jour.
final ordersListProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final repository = ref.watch(ordersRepositoryProvider);
  final result = await repository.fetchOrders();
  return result.when(success: (orders) => orders, failure: (f) => throw f);
});

final activeOrdersProvider = Provider.autoDispose<AsyncValue<List<Order>>>((ref) {
  return ref.watch(ordersListProvider).whenData((orders) => orders.where((o) => o.isActive).toList());
});

final historyOrdersProvider = Provider.autoDispose<AsyncValue<List<Order>>>((ref) {
  return ref.watch(ordersListProvider).whenData((orders) => orders.where((o) => !o.isActive).toList());
});

final orderDetailProvider = FutureProvider.autoDispose.family<Order, String>((ref, orderId) async {
  final repository = ref.watch(ordersRepositoryProvider);
  final result = await repository.fetchOrder(orderId);
  return result.when(success: (order) => order, failure: (f) => throw f);
});
