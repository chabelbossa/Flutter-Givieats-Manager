import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class ClientService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchClients({String? restaurantId, int page = 1, int itemsPerPage = 30, Map<String, dynamic>? filters}) async {
    if (_demo.isDemoMode) return DemoDataSource.clientsJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) throw ApiException('Restaurant non configuré', statusCode: 0);
    final queryParams = <String, dynamic>{
      'page': page,
      'itemsPerPage': itemsPerPage,
      ...?filters,
    };
    final response = await _api.get(
      ApiConstants.restaurantClients(restId),
      queryParameters: queryParams,
    );
    return _api.parseCollection(response.data, (json) => json);
  }

  Future<Map<String, dynamic>?> fetchClientDetail(String restaurantId, String clientId) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.clientsJson.firstWhere((c) => c['id'].toString() == clientId, orElse: () => DemoDataSource.clientsJson.first);
    }
    try {
      final response = await _api.get(ApiConstants.restaurantClientDetail(restaurantId, clientId));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchClientCommandes(String restaurantId, String clientId) async {
    if (_demo.isDemoMode) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantClientCommandes(restaurantId, clientId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<bool> updateClientNotes(String restaurantId, String clientId, String notes) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(
        ApiConstants.restaurantClientNotes(restaurantId, clientId),
        data: {'notes': notes},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> exportClients(String restaurantId) async {
    if (_demo.isDemoMode) return {'status': 'demo'};
    try {
      final response = await _api.post(ApiConstants.restaurantClientsExport(restaurantId));
      return response.data;
    } catch (_) {
      return null;
    }
  }
}
