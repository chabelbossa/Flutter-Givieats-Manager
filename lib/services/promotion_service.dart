import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class PromotionService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchPromotions({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.promotionsJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantPromotions(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchPromotionDetail(String restaurantId, String id) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.promotionsJson.firstWhere((p) => p['id'].toString() == id, orElse: () => DemoDataSource.promotionsJson.first);
    }
    try {
      final response = await _api.get(ApiConstants.restaurantPromotionDetail(restaurantId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createPromotion(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {...data, 'id': 'demo-promo-${DateTime.now().millisecondsSinceEpoch}'};
    try {
      final response = await _api.post(ApiConstants.promotionNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updatePromotion(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.promotionUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePromotion(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.promotionDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> togglePromotion(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.promotionSetOnOrOff(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchFidelityProgram({String? restaurantId}) async {
    if (_demo.isDemoMode) return {
      'id': 'fidelity-demo-1',
      'isActive': true,
      'pointsParEuro': 10,
      'seuilRecompense': 100,
      'reductionRecompense': 5,
    };
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return null;
    try {
      final response = await _api.get(ApiConstants.restaurantFidelityProgram(restId));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> toggleFidelityProgram({String? restaurantId}) async {
    if (_demo.isDemoMode) return true;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return false;
    try {
      await _api.patch(ApiConstants.restaurantFidelityToggle(restId));
      return true;
    } catch (_) {
      return false;
    }
  }
}
