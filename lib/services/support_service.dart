import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';

class SupportService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<Map<String, dynamic>?> submitTicket({
    required String objet,
    required String email,
    required String message,
    String? category,
  }) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final data = <String, dynamic>{
        'objet': objet,
        'email': email,
        'message': message,
      };
      if (category != null && category.isNotEmpty) {
        data['categorie'] = category;
      }
      final restId = _api.restaurantId;
      if (restId != null) {
        data['restaurant'] = '/api/restaurants/$restId';
      }
      final response = await _api.post(ApiConstants.supportTicketNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchTickets() async {
    if (_demo.isDemoMode) return [];
    final restId = _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.supportTickets(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchTicketDetail(String id) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(ApiConstants.supportTicketDetail(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }
}
