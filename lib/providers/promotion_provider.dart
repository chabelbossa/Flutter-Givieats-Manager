import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/promotion_service.dart';

class PromotionState {
  final List<Map<String, dynamic>> promotions;
  final Map<String, dynamic>? fidelityProgram;
  final bool isLoading;
  final String? error;

  const PromotionState({
    this.promotions = const [],
    this.fidelityProgram,
    this.isLoading = false,
    this.error,
  });

  PromotionState copyWith({
    List<Map<String, dynamic>>? promotions,
    Map<String, dynamic>? fidelityProgram,
    bool? isLoading,
    String? error,
  }) {
    return PromotionState(
      promotions: promotions ?? this.promotions,
      fidelityProgram: fidelityProgram ?? this.fidelityProgram,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PromotionNotifier extends StateNotifier<PromotionState> {
  final PromotionService _service = PromotionService();
  DateTime? _lastLoadTime;
  static const _cacheDuration = Duration(minutes: 3);

  PromotionNotifier() : super(const PromotionState());

  Future<void> loadAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _lastLoadTime != null && state.promotions.isNotEmpty &&
        DateTime.now().difference(_lastLoadTime!) < _cacheDuration) {
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _service.fetchPromotions(),
        _service.fetchFidelityProgram(),
      ]);
      _lastLoadTime = DateTime.now();
      state = PromotionState(
        promotions: results[0] as List<Map<String, dynamic>>,
        fidelityProgram: results[1] as Map<String, dynamic>?,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createPromotion(Map<String, dynamic> data) async {
    final result = await _service.createPromotion(data);
    if (result != null) {
      await loadAll(forceRefresh: true);
      return true;
    }
    return false;
  }

  Future<bool> updatePromotion(String id, Map<String, dynamic> data) async {
    final success = await _service.updatePromotion(id, data);
    if (success) await loadAll(forceRefresh: true);
    return success;
  }

  Future<bool> deletePromotion(String id) async {
    final success = await _service.deletePromotion(id);
    if (success) await loadAll(forceRefresh: true);
    return success;
  }

  Future<bool> togglePromotion(String id) async {
    final success = await _service.togglePromotion(id);
    if (success) await loadAll(forceRefresh: true);
    return success;
  }

  Future<bool> toggleFidelityProgram() async {
    final success = await _service.toggleFidelityProgram();
    if (success) await loadAll(forceRefresh: true);
    return success;
  }
}

final promotionProvider = StateNotifierProvider<PromotionNotifier, PromotionState>((ref) {
  return PromotionNotifier();
});
