import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';
import 'demo_data_source.dart';

class DonationService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchDons({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.donsJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantDons(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchCagnotteRestaurants() async {
    if (_demo.isDemoMode) return DemoDataSource.cagnotteRestaurantsJson;
    try {
      final response = await _api.get(ApiConstants.cagnotteRestaurants);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchCagnotteDetail(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.cagnotteDetailJson;
    try {
      final response = await _api.get(ApiConstants.cagnotteRestaurantDetail(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchMenusSolidaires({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.menusSolidairesJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantMenusSolidaires(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createMenuSolidaire(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.menuSolidaireNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchPaniersSolidaires({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.paniersSolidairesJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantPaniersSolidaires(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createPanierInvendu(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.paniersInvendusNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updatePanierInvendu(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.paniersInvendusUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePanierInvendu(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.paniersInvendusDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> togglePanierInvendu(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.paniersInvendusSetOnOrOff(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchImpactSocial() async {
    if (_demo.isDemoMode) return DemoDataSource.impactSocialJson;
    try {
      final response = await _api.get(ApiConstants.impactSocial);
      return response.data is Map<String, dynamic> ? response.data : null;
    } catch (_) {
      return null;
    }
  }
}
