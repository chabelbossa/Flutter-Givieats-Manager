import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';
import '../services/restaurant_service.dart';
import '../models/restaurant.dart';

class RestaurantState {
  final Restaurant? restaurant;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? establishment;
  final Map<String, dynamic>? timetable;
  final Map<String, dynamic>? orderSettings;
  final Map<String, dynamic>? informations;
  final Map<String, dynamic>? teamSettings;
  final Map<String, dynamic>? feedbackSettings;
  final Map<String, dynamic>? paymentSettings;
  final Map<String, dynamic>? invoiceSettings;
  final List<Map<String, dynamic>> restaurantTypes;
  final List<Map<String, dynamic>> restaurantTags;
  final List<Map<String, dynamic>> commentaires;
  final Map<String, dynamic>? commentairesStats;

  const RestaurantState({
    this.restaurant,
    this.isLoading = false,
    this.error,
    this.establishment,
    this.timetable,
    this.orderSettings,
    this.informations,
    this.teamSettings,
    this.feedbackSettings,
    this.paymentSettings,
    this.invoiceSettings,
    this.restaurantTypes = const [],
    this.restaurantTags = const [],
    this.commentaires = const [],
    this.commentairesStats,
  });

  Set<String> get enabledOrderModes {
    final modes = <String>{};
    final os = orderSettings;
    if (os != null) {
      if (os['reservationEnabled'] == true || os['reservation'] == true) modes.add('reservation');
      if (os['emporterEnabled'] == true || os['aEmporter'] == true || os['emporter'] == true) modes.add('a_emporter');
      if (os['livraisonEnabled'] == true || os['livraison'] == true) modes.add('livraison');
      if (modes.isNotEmpty) return modes;
    }
    final r = restaurant;
    if (r != null && r.modeCommande.isNotEmpty) {
      if (r.surPlaceActive) modes.add('reservation');
      if (r.aEmporterActive) modes.add('a_emporter');
      if (r.livraisonActive) modes.add('livraison');
      if (modes.isNotEmpty) return modes;
    }
    return {'reservation', 'a_emporter', 'livraison'};
  }

  bool get isReservationEnabled => enabledOrderModes.contains('reservation');
  bool get isEmporterEnabled => enabledOrderModes.contains('a_emporter');
  bool get isLivraisonEnabled => enabledOrderModes.contains('livraison');
  bool get isSurPlaceEnabled => enabledOrderModes.contains('reservation');
  bool get isDeliveryOrTakeawayEnabled => isLivraisonEnabled || isEmporterEnabled;

  RestaurantState copyWith({
    Restaurant? restaurant,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? establishment,
    Map<String, dynamic>? timetable,
    Map<String, dynamic>? orderSettings,
    Map<String, dynamic>? informations,
    Map<String, dynamic>? teamSettings,
    Map<String, dynamic>? feedbackSettings,
    Map<String, dynamic>? paymentSettings,
    Map<String, dynamic>? invoiceSettings,
    List<Map<String, dynamic>>? restaurantTypes,
    List<Map<String, dynamic>>? restaurantTags,
    List<Map<String, dynamic>>? commentaires,
    Map<String, dynamic>? commentairesStats,
  }) {
    return RestaurantState(
      restaurant: restaurant ?? this.restaurant,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      establishment: establishment ?? this.establishment,
      timetable: timetable ?? this.timetable,
      orderSettings: orderSettings ?? this.orderSettings,
      informations: informations ?? this.informations,
      teamSettings: teamSettings ?? this.teamSettings,
      feedbackSettings: feedbackSettings ?? this.feedbackSettings,
      paymentSettings: paymentSettings ?? this.paymentSettings,
      invoiceSettings: invoiceSettings ?? this.invoiceSettings,
      restaurantTypes: restaurantTypes ?? this.restaurantTypes,
      restaurantTags: restaurantTags ?? this.restaurantTags,
      commentaires: commentaires ?? this.commentaires,
      commentairesStats: commentairesStats ?? this.commentairesStats,
    );
  }
}

class RestaurantNotifier extends StateNotifier<RestaurantState> {
  final RestaurantService _service = RestaurantService();
  final ApiClient _api = ApiClient();
  DateTime? _lastRestaurantLoad;

  RestaurantNotifier() : super(const RestaurantState());

  Future<void> loadRestaurant({bool forceRefresh = false}) async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    if (!forceRefresh && _lastRestaurantLoad != null && state.restaurant != null &&
        DateTime.now().difference(_lastRestaurantLoad!).inMinutes < 5) {
      return;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final restaurant = await _service.fetchRestaurantDetails(restId);
      _lastRestaurantLoad = DateTime.now();
      state = state.copyWith(restaurant: restaurant, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadEstablishment() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchEstablishment(restId);
      if (data != null) {
        state = state.copyWith(establishment: data);
      } else if (state.restaurant != null) {
        state = state.copyWith(establishment: _restaurantToEstablishment(state.restaurant!));
      }
    } catch (e) {
      if (state.restaurant != null) {
        state = state.copyWith(establishment: _restaurantToEstablishment(state.restaurant!));
      }
    }
  }

  Map<String, dynamic> _restaurantToEstablishment(Restaurant r) {
    return {
      'nomRestaurant': r.nom,
      'adressePostale': r.adresse ?? '',
      'numeroTelephoneRestaurant': r.telephone ?? '',
      'numeroTelephoneReservation': r.telephoneReservation ?? '',
      'emailRestaurant': r.email ?? '',
      'numeroSiret': r.siret ?? '',
      'contentUrlPhotoRestaurant': r.photoUrl ?? '',
      'contentUrlLogoRestaurant': r.logoUrl ?? '',
    };
  }

  Future<bool> updateEstablishment(dynamic data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateEstablishment(restId, data);
    if (success) await loadEstablishment();
    return success;
  }

  Future<void> loadTimetable() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchTimetable(restId);
      state = state.copyWith(timetable: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> updateTimetable(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateTimetable(restId, data);
    if (success) await loadTimetable();
    return success;
  }

  Future<void> loadOrderSettings() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchOrderSettings(restId);
      state = state.copyWith(orderSettings: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> updateOrderSettings(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateOrderSettings(restId, data);
    if (success) await loadOrderSettings();
    return success;
  }

  Future<void> loadInformations() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchInformations(restId);
      state = state.copyWith(informations: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> updateInformations(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateInformations(restId, data);
    if (success) await loadInformations();
    return success;
  }

  Future<void> loadTeamSettings() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchTeamSettings(restId);
      state = state.copyWith(teamSettings: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadFeedbackSettings() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final results = await Future.wait([
        _service.fetchFeedbackSettings(restId),
        _service.fetchCommentaires(restId),
        _service.fetchCommentairesStats(restId),
      ]);
      state = state.copyWith(
        feedbackSettings: results[0] as Map<String, dynamic>?,
        commentaires: results[1] as List<Map<String, dynamic>>,
        commentairesStats: results[2] as Map<String, dynamic>?,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadPaymentSettings() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchPaymentSettings(restId);
      state = state.copyWith(paymentSettings: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadInvoiceSettings() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final data = await _service.fetchInvoiceSettings(restId);
      state = state.copyWith(invoiceSettings: data);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> updateFeedbackSettings(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateFeedbackSettings(restId, data);
    if (success) await loadFeedbackSettings();
    return success;
  }

  Future<bool> updatePaymentSettings(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updatePaymentSettings(restId, data);
    if (success) await loadPaymentSettings();
    return success;
  }

  Future<Map<String, dynamic>?> fetchSepaMandate() async {
    final restId = _api.restaurantId;
    if (restId == null) return null;
    return await _service.fetchSepaMandate(restId);
  }

  Future<Map<String, dynamic>?> createSepaMandate() async {
    final restId = _api.restaurantId;
    if (restId == null) return null;
    return await _service.createSepaMandate(restId);
  }

  Future<bool> updateInvoiceSettings(Map<String, dynamic> data) async {
    final restId = _api.restaurantId;
    if (restId == null) return false;
    final success = await _service.updateInvoiceSettings(restId, data);
    if (success) await loadInvoiceSettings();
    return success;
  }

  Future<void> loadRestaurantTypes() async {
    try {
      final types = await _service.fetchRestaurantTypes();
      state = state.copyWith(restaurantTypes: types);
    } catch (_) {}
  }

  Future<void> loadRestaurantTags() async {
    final restId = _api.restaurantId;
    if (restId == null) return;
    try {
      final tags = await _service.fetchTags(restId);
      state = state.copyWith(restaurantTags: tags);
    } catch (_) {}
  }

  Future<void> loadAllSettings() async {
    await loadRestaurant();
  }
}

final restaurantProvider = StateNotifierProvider<RestaurantNotifier, RestaurantState>((ref) {
  return RestaurantNotifier();
});
