import 'package:collection/collection.dart';
import 'package:dio/dio.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/models/address.dart';
import 'models/order.dart';
import 'models/order_article.dart';
import 'models/order_enums.dart';
import 'models/order_timeline_event.dart';

class NewOrderPayload {
  const NewOrderPayload({
    required this.services,
    required this.articles,
    required this.collectionMethod,
    required this.deliveryMethod,
    this.address,
    this.timeSlot,
    this.specialInstructions,
    this.photoUrls = const [],
    this.paymentMethod,
  });

  final List<ServiceType> services;
  final List<OrderArticle> articles;
  final CollectionMethod collectionMethod;
  final DeliveryMethod deliveryMethod;
  final Address? address;
  final String? timeSlot;
  final String? specialInstructions;
  final List<String> photoUrls;
  final PaymentMethod? paymentMethod;
}

abstract class OrdersRepository {
  Future<Result<List<Order>>> fetchOrders();
  Future<Result<Order>> fetchOrder(String orderId);
  Future<Result<Order>> createOrder(NewOrderPayload payload);
  Future<Result<void>> rateOrder({required String orderId, required int rating, String? review});
  Future<Result<Map<String, dynamic>>> pollOrderStatus(String orderId);
}

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._dio);

  final Dio _dio;

  final List<Order> _mockOrders = _buildMockOrders();

  @override
  Future<Result<List<Order>>> fetchOrders() async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return Success(List.unmodifiable(_mockOrders));
    }
    try {
      final response = await _dio.get('/orders');
      final orders = (response.data['data'] as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
      return Success(orders);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<Order>> fetchOrder(String orderId) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final order = _mockOrders.where((o) => o.id == orderId).firstOrNull;
      if (order == null) return const Error(ServerFailure('Commande introuvable.'));
      return Success(order);
    }
    try {
      final response = await _dio.get('/orders/$orderId');
      return Success(Order.fromJson(response.data['data'] as Map<String, dynamic>));
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<Order>> createOrder(NewOrderPayload payload) async {
    final total = payload.articles.fold<int>(0, (sum, a) => sum + a.subtotal);

    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 800));
      final now = DateTime.now();
      final order = Order(
        id: 'o_${now.millisecondsSinceEpoch}',
        code: 'PC-${1000 + _mockOrders.length}',
        status: OrderStatus.recu,
        services: payload.services,
        articles: payload.articles,
        totalPrice: total,
        createdAt: now,
        estimatedReadyAt: now.add(const Duration(hours: 48)),
        collectionMethod: payload.collectionMethod,
        deliveryMethod: payload.deliveryMethod,
        address: payload.address,
        timeSlot: payload.timeSlot,
        specialInstructions: payload.specialInstructions,
        photoUrls: payload.photoUrls,
        paymentMethod: payload.paymentMethod,
        timeline: [OrderTimelineEvent(status: OrderStatus.recu, timestamp: now)],
      );
      _mockOrders.insert(0, order);
      return Success(order);
    }

    try {
      final response = await _dio.post(
        '/orders',
        data: {
          'services': payload.services.map((s) => s.name).toList(),
          'articles': payload.articles.map((a) => a.toJson()).toList(),
          'collection_method': payload.collectionMethod.name,
          'delivery_method': payload.deliveryMethod.name,
          'address_id': payload.address?.id,
          'time_slot': payload.timeSlot,
          'special_instructions': payload.specialInstructions,
          'photo_urls': payload.photoUrls,
          'payment_method': payload.paymentMethod?.name,
        },
      );
      return Success(Order.fromJson(response.data['data'] as Map<String, dynamic>));
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> rateOrder({required String orderId, required int rating, String? review}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 400));
      final index = _mockOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _mockOrders[index] = _mockOrders[index].copyWith(rating: rating, review: review);
      }
      return const Success(null);
    }
    try {
      await _dio.post('/orders/$orderId/rating', data: {'rating': rating, 'review': review});
      return const Success(null);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> pollOrderStatus(String orderId) async {
    if (Env.useMockData) {
      final order = _mockOrders.where((o) => o.id == orderId).firstOrNull;
      if (order == null) return const Error(ServerFailure('Commande introuvable.'));
      return Success({'status': order.status.name, 'timeline': order.timeline.map((e) => e.toJson()).toList()});
    }
    try {
      final response = await _dio.get('/orders/$orderId/status');
      return Success(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      return Error(mapDioExceptionToFailure(e));
    }
  }
}

List<Order> _buildMockOrders() {
  final now = DateTime.now();
  return [
    Order(
      id: 'o_active_1',
      code: 'PC-1042',
      status: OrderStatus.repassage,
      services: const [ServiceType.lavage, ServiceType.repassage],
      articles: const [
        OrderArticle(name: 'Chemise', quantity: 4, unitPrice: 1000, catalogItemId: 'c_chemise'),
        OrderArticle(name: 'Pantalon', quantity: 2, unitPrice: 1200, catalogItemId: 'c_pantalon'),
      ],
      totalPrice: 6400,
      createdAt: now.subtract(const Duration(hours: 20)),
      estimatedReadyAt: now.add(const Duration(hours: 4)),
      collectionMethod: CollectionMethod.domicile,
      deliveryMethod: DeliveryMethod.domicile,
      timeSlot: 'Aujourd\'hui, 14h - 16h',
      timeline: [
        OrderTimelineEvent(status: OrderStatus.recu, timestamp: now.subtract(const Duration(hours: 20))),
        OrderTimelineEvent(status: OrderStatus.lavage, timestamp: now.subtract(const Duration(hours: 16))),
        OrderTimelineEvent(status: OrderStatus.sechage, timestamp: now.subtract(const Duration(hours: 10))),
        OrderTimelineEvent(status: OrderStatus.repassage, timestamp: now.subtract(const Duration(hours: 2))),
      ],
    ),
    Order(
      id: 'o_history_1',
      code: 'PC-1031',
      status: OrderStatus.livre,
      services: const [ServiceType.nettoyageASec],
      articles: const [
        OrderArticle(name: 'Costume 2 pièces', quantity: 1, unitPrice: 4500, catalogItemId: 'c_costume'),
      ],
      totalPrice: 4500,
      createdAt: now.subtract(const Duration(days: 5)),
      collectionMethod: CollectionMethod.boutique,
      deliveryMethod: DeliveryMethod.boutique,
      paid: true,
      paymentMethod: PaymentMethod.orangeMoney,
      rating: 5,
      timeline: [
        OrderTimelineEvent(status: OrderStatus.recu, timestamp: now.subtract(const Duration(days: 5))),
        OrderTimelineEvent(status: OrderStatus.livre, timestamp: now.subtract(const Duration(days: 4))),
      ],
    ),
    Order(
      id: 'o_history_2',
      code: 'PC-1019',
      status: OrderStatus.livre,
      services: const [ServiceType.lavage, ServiceType.repassage],
      articles: const [
        OrderArticle(name: 'Drap / Parure de lit', quantity: 2, unitPrice: 2000, catalogItemId: 'c_drap'),
      ],
      totalPrice: 4000,
      createdAt: now.subtract(const Duration(days: 12)),
      collectionMethod: CollectionMethod.domicile,
      deliveryMethod: DeliveryMethod.domicile,
      paid: true,
      paymentMethod: PaymentMethod.wave,
      timeline: [
        OrderTimelineEvent(status: OrderStatus.recu, timestamp: now.subtract(const Duration(days: 12))),
        OrderTimelineEvent(status: OrderStatus.livre, timestamp: now.subtract(const Duration(days: 11))),
      ],
    ),
  ];
}
