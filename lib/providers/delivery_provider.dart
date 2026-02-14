import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/delivery.dart';
import '../services/delivery_service.dart';
import '../config/translations.dart';

class DeliveryState {
  final List<DeliveryProvider> providers;
  final List<DeliveryFee> fees;
  final Map<String, LivraisonCommande> livraisonsByOrder;
  final bool isLoading;
  final bool isDispatching;
  final String? error;
  final String? dispatchingOrderId;

  const DeliveryState({
    this.providers = const [],
    this.fees = const [],
    this.livraisonsByOrder = const {},
    this.isLoading = false,
    this.isDispatching = false,
    this.error,
    this.dispatchingOrderId,
  });

  DeliveryState copyWith({
    List<DeliveryProvider>? providers,
    List<DeliveryFee>? fees,
    Map<String, LivraisonCommande>? livraisonsByOrder,
    bool? isLoading,
    bool? isDispatching,
    String? error,
    String? dispatchingOrderId,
  }) {
    return DeliveryState(
      providers: providers ?? this.providers,
      fees: fees ?? this.fees,
      livraisonsByOrder: livraisonsByOrder ?? this.livraisonsByOrder,
      isLoading: isLoading ?? this.isLoading,
      isDispatching: isDispatching ?? this.isDispatching,
      error: error,
      dispatchingOrderId: dispatchingOrderId,
    );
  }

  LivraisonCommande? getLivraisonForOrder(String orderId) {
    return livraisonsByOrder[orderId];
  }
}

class DeliveryNotifier extends StateNotifier<DeliveryState> {
  final DeliveryService _service = DeliveryService();

  DeliveryNotifier() : super(const DeliveryState());

  Future<void> loadProviders() async {
    if (state.providers.isNotEmpty) return;
    state = state.copyWith(isLoading: true);
    try {
      final providers = await _service.fetchProviders();
      final fees = await _service.fetchFees();
      state = state.copyWith(providers: providers, fees: fees, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<LivraisonCommande?> fetchLivraisonForOrder(String orderId) async {
    final cached = state.livraisonsByOrder[orderId];
    if (cached != null) return cached;

    final livraison = await _service.fetchLivraisonForOrder(orderId);
    if (livraison != null) {
      final updated = Map<String, LivraisonCommande>.from(state.livraisonsByOrder);
      updated[orderId] = livraison;
      state = state.copyWith(livraisonsByOrder: updated);
    }
    return livraison;
  }

  Future<LivraisonCommande?> autoDispatchForOrder(String commandeId) async {
    final existing = state.livraisonsByOrder[commandeId];
    if (existing != null) return existing;

    state = state.copyWith(isDispatching: true, dispatchingOrderId: commandeId);

    try {
      if (state.providers.isEmpty) {
        await loadProviders();
      }

      if (state.providers.isEmpty) {
        state = state.copyWith(
          isDispatching: false,
          dispatchingOrderId: null,
          error: AppTranslations.get('no_delivery_providers'),
        );
        return null;
      }

      final result = await _service.autoDispatch(
        commandeClientId: commandeId,
        providers: state.providers,
        fees: state.fees,
      );

      if (result != null) {
        final updated = Map<String, LivraisonCommande>.from(state.livraisonsByOrder);
        updated[commandeId] = result;
        state = state.copyWith(
          isDispatching: false,
          dispatchingOrderId: null,
          livraisonsByOrder: updated,
        );
      } else {
        state = state.copyWith(
          isDispatching: false,
          dispatchingOrderId: null,
          error: AppTranslations.get('dispatch_failed'),
        );
      }

      return result;
    } catch (e) {
      state = state.copyWith(
        isDispatching: false,
        dispatchingOrderId: null,
        error: '${AppTranslations.get('dispatch_failed')}: $e',
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final deliveryProvider = StateNotifierProvider<DeliveryNotifier, DeliveryState>((ref) {
  return DeliveryNotifier();
});
