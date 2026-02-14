import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class FaqService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchFaqRestaurants() async {
    if (_demo.isDemoMode) return DemoDataSource.faqJson;
    try {
      final response = await _api.get(ApiConstants.faqRestaurants);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchFaqRestaurantDetail(String id) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.faqJson.firstWhere((f) => f['id'].toString() == id, orElse: () => DemoDataSource.faqJson.first);
    }
    try {
      final response = await _api.get(ApiConstants.faqRestaurantDetail(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createFaqRestaurant(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {...data, 'id': 'demo-faq-${DateTime.now().millisecondsSinceEpoch}'};
    try {
      final response = await _api.post(ApiConstants.faqRestaurantsNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchFaqClients() async {
    if (_demo.isDemoMode) return DemoDataSource.faqJson;
    try {
      final response = await _api.get(ApiConstants.faqClients);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchQuestions({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.faqJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantQuestions(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }
}
