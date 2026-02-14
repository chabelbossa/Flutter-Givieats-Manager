import '../config/constants.dart';
import '../config/translations.dart';
import '../models/order.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class OrdersService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Order>> fetchOrders({String? restaurantId, int page = 1, int itemsPerPage = 30, Map<String, dynamic>? filters}) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoOrders;
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) throw ApiException(AppTranslations.get('error_restaurant_not_configured'), statusCode: 0);
    final queryParams = <String, dynamic>{
      'page': page,
      'itemsPerPage': itemsPerPage,
      ...?filters,
    };
    final response = await _api.get(
      ApiConstants.restaurantCommandes(restId),
      queryParameters: queryParams,
    );
    return _api.parseCollection(response.data, Order.fromJson);
  }

  Future<List<Order>> fetchReceivedOrders({String? restaurantId}) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoOrders.where((o) => o.etat.contains('Nouvelle')).toList();
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) throw ApiException(AppTranslations.get('error_restaurant_not_configured'), statusCode: 0);
    final response = await _api.get(ApiConstants.commandesRecues(restId));
    return _api.parseCollection(response.data, Order.fromJson);
  }

  Future<Order> fetchOrder(String id, {String? restaurantId}) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoOrders.firstWhere((o) => o.id == id, orElse: () => DemoDataSource.demoOrders.first);
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) throw ApiException(AppTranslations.get('error_restaurant_not_configured'), statusCode: 0);
    final response = await _api.get(ApiConstants.restaurantCommandeDetail(restId, id));
    return Order.fromJson(response.data);
  }

  Future<Order> createOrder(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoOrders.first;
    }
    final response = await _api.post(ApiConstants.commandeNew, data: data);
    return Order.fromJson(response.data);
  }

  Future<void> acceptOrder(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeAccepter(id));
  }

  Future<void> refuseOrder(String id, {String? reason}) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeRefuser(id), data: reason != null ? {'motif': reason} : null);
  }

  Future<void> startPreparation(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeDemarrerPreparation(id));
  }

  Future<void> markReady(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeMarquerPrete(id));
  }

  Future<void> startDelivery(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeDemarrerLivraison(id));
  }

  Future<void> markDelivered(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeMarquerLivree(id));
  }

  Future<void> markConsumed(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeMarquerConsommee(id));
  }

  Future<void> cancelOrder(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeAnnuler(id));
  }

  Future<void> startService(String id) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeStartService(id));
  }

  Future<void> endOrExtendService(String id, {required String action}) async {
    if (_demo.isDemoMode) return;
    await _api.patch(
      ApiConstants.commandeEndOrExtendService(id),
      data: {'action': action},
    );
  }

  Future<void> updateOrder(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return;
    await _api.patch(ApiConstants.commandeUpdatePatch(id), data: data);
  }

  Future<Map<String, dynamic>?> fetchCommandeStatuses() async {
    if (_demo.isDemoMode) return {};
    final response = await _api.get(ApiConstants.commandeStatus);
    return response.data;
  }

  Future<Order> createGroupedOrder(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoOrders.first;
    }
    final response = await _api.post(ApiConstants.commandeGroupeeNew, data: data);
    return Order.fromJson(response.data);
  }
}
