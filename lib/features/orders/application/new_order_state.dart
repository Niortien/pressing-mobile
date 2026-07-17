import '../../../shared/models/address.dart';
import '../data/models/order.dart';
import '../data/models/order_article.dart';
import '../data/models/order_enums.dart';

/// Les 4 étapes de l'assistant "Nouvelle commande".
enum NewOrderStep { services, articles, collecteLivraison, recap }

class NewOrderState {
  const NewOrderState({
    this.step = NewOrderStep.services,
    this.selectedServices = const {},
    this.articles = const [],
    this.specialInstructions = '',
    this.photoPaths = const [],
    this.collectionMethod = CollectionMethod.boutique,
    this.deliveryMethod = DeliveryMethod.boutique,
    this.address,
    this.timeSlot,
    this.paymentMethod,
    this.isSubmitting = false,
    this.errorMessage,
    this.createdOrder,
  });

  final NewOrderStep step;
  final Set<ServiceType> selectedServices;
  final List<OrderArticle> articles;
  final String specialInstructions;
  final List<String> photoPaths;
  final CollectionMethod collectionMethod;
  final DeliveryMethod deliveryMethod;
  final Address? address;
  final String? timeSlot;
  final PaymentMethod? paymentMethod;
  final bool isSubmitting;
  final String? errorMessage;
  final Order? createdOrder;

  int get totalArticleCount => articles.fold(0, (sum, a) => sum + a.quantity);

  int get estimatedTotal => articles.fold(0, (sum, a) => sum + a.subtotal);

  bool get canProceedFromServices => selectedServices.isNotEmpty;
  bool get canProceedFromArticles => articles.isNotEmpty;
  bool get canProceedFromCollecteLivraison =>
      collectionMethod == CollectionMethod.boutique || address != null;
  bool get canSubmit => canProceedFromServices && canProceedFromArticles;

  NewOrderState copyWith({
    NewOrderStep? step,
    Set<ServiceType>? selectedServices,
    List<OrderArticle>? articles,
    String? specialInstructions,
    List<String>? photoPaths,
    CollectionMethod? collectionMethod,
    DeliveryMethod? deliveryMethod,
    Address? address,
    bool clearAddress = false,
    String? timeSlot,
    PaymentMethod? paymentMethod,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    Order? createdOrder,
  }) {
    return NewOrderState(
      step: step ?? this.step,
      selectedServices: selectedServices ?? this.selectedServices,
      articles: articles ?? this.articles,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      photoPaths: photoPaths ?? this.photoPaths,
      collectionMethod: collectionMethod ?? this.collectionMethod,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      address: clearAddress ? null : (address ?? this.address),
      timeSlot: timeSlot ?? this.timeSlot,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdOrder: createdOrder ?? this.createdOrder,
    );
  }
}
