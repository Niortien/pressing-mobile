import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/address.dart';
import '../data/models/order_article.dart';
import '../data/models/order_enums.dart';
import '../data/orders_repository.dart';
import 'new_order_state.dart';
import 'orders_providers.dart';

final newOrderControllerProvider = NotifierProvider.autoDispose<NewOrderController, NewOrderState>(
  NewOrderController.new,
);

class NewOrderController extends AutoDisposeNotifier<NewOrderState> {
  @override
  NewOrderState build() => const NewOrderState();

  static const _steps = NewOrderStep.values;

  void toggleService(ServiceType service) {
    final next = {...state.selectedServices};
    if (!next.remove(service)) next.add(service);
    state = state.copyWith(selectedServices: next);
  }

  void addOrIncrementArticle({required String name, required int unitPrice, String? catalogItemId}) {
    final index = state.articles.indexWhere((a) => a.catalogItemId == catalogItemId && catalogItemId != null);
    if (index != -1) {
      final updated = [...state.articles];
      updated[index] = updated[index].copyWith(quantity: updated[index].quantity + 1);
      state = state.copyWith(articles: updated);
    } else {
      state = state.copyWith(
        articles: [
          ...state.articles,
          OrderArticle(name: name, quantity: 1, unitPrice: unitPrice, catalogItemId: catalogItemId),
        ],
      );
    }
  }

  void addCustomArticle({required String name, required int quantity, String? note}) {
    state = state.copyWith(
      articles: [...state.articles, OrderArticle(name: name, quantity: quantity, unitPrice: 0, note: note)],
    );
  }

  void updateArticleQuantity(int index, int quantity) {
    if (quantity <= 0) {
      removeArticle(index);
      return;
    }
    final updated = [...state.articles];
    updated[index] = updated[index].copyWith(quantity: quantity);
    state = state.copyWith(articles: updated);
  }

  void removeArticle(int index) {
    final updated = [...state.articles]..removeAt(index);
    state = state.copyWith(articles: updated);
  }

  void setInstructions(String value) => state = state.copyWith(specialInstructions: value);

  void addPhoto(String path) => state = state.copyWith(photoPaths: [...state.photoPaths, path]);

  void removePhoto(String path) =>
      state = state.copyWith(photoPaths: state.photoPaths.where((p) => p != path).toList());

  void setCollectionMethod(CollectionMethod method) {
    state = state.copyWith(
      collectionMethod: method,
      clearAddress: method == CollectionMethod.boutique && state.deliveryMethod == DeliveryMethod.boutique,
    );
  }

  void setDeliveryMethod(DeliveryMethod method) => state = state.copyWith(deliveryMethod: method);

  void setAddress(Address address) => state = state.copyWith(address: address);

  void setTimeSlot(String slot) => state = state.copyWith(timeSlot: slot);

  void setPaymentMethod(PaymentMethod method) => state = state.copyWith(paymentMethod: method);

  void goToStep(NewOrderStep step) => state = state.copyWith(step: step);

  void nextStep() {
    final index = _steps.indexOf(state.step);
    if (index < _steps.length - 1) state = state.copyWith(step: _steps[index + 1]);
  }

  void previousStep() {
    final index = _steps.indexOf(state.step);
    if (index > 0) state = state.copyWith(step: _steps[index - 1]);
  }

  Future<bool> submit() async {
    if (!state.canSubmit) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);

    final repository = ref.read(ordersRepositoryProvider);
    final result = await repository.createOrder(
      NewOrderPayload(
        services: state.selectedServices.toList(),
        articles: state.articles,
        collectionMethod: state.collectionMethod,
        deliveryMethod: state.deliveryMethod,
        address: state.address,
        timeSlot: state.timeSlot,
        specialInstructions: state.specialInstructions.isEmpty ? null : state.specialInstructions,
        photoUrls: state.photoPaths,
        paymentMethod: state.paymentMethod,
      ),
    );

    return result.when(
      success: (order) {
        state = state.copyWith(isSubmitting: false, createdOrder: order);
        ref.invalidate(ordersListProvider);
        return true;
      },
      failure: (f) {
        state = state.copyWith(isSubmitting: false, errorMessage: f.message);
        return false;
      },
    );
  }
}
