import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';
import 'demo_data_source.dart';

class TableService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchSalles({String? restaurantId}) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.sallesJson.map((s) {
        final copy = Map<String, dynamic>.from(s);
        copy.remove('tables');
        return copy;
      }).toList();
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantSalles(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchSalleDetail(String restaurantId, String id) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(ApiConstants.restaurantSalleDetail(restaurantId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createSalle(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.salleNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateSalle(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.salleUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSalleFile(String id, String filePath) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.uploadPatch(ApiConstants.salleUpdateFile(id), filePath);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteSalle(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.salleDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchSalleTables(String salleId) async {
    if (_demo.isDemoMode) {
      final salle = DemoDataSource.sallesJson.firstWhere(
        (s) => s['id']?.toString() == salleId,
        orElse: () => <String, dynamic>{},
      );
      final tables = salle['tables'];
      if (tables is List) return tables.cast<Map<String, dynamic>>();
      return [];
    }
    try {
      final response = await _api.get(ApiConstants.salleTables(salleId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchSalleTableDetail(String salleId, String id) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(ApiConstants.salleTableDetail(salleId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchSalleDecorations(String salleId) async {
    if (_demo.isDemoMode) return [];
    try {
      final response = await _api.get(ApiConstants.salleDecorations(salleId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createTable(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.tableNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateTable(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.tableUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteTable(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.tableDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> createDecoration(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.decorationNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateDecoration(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.decorationUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteDecoration(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.decorationDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchChartePlanTables({String? restaurantId}) async {
    if (_demo.isDemoMode) {
      return [
        {'id': 'cpt-1', 'nom': 'Carrée 2 places', 'forme': 'carre', 'capacite': 2},
        {'id': 'cpt-2', 'nom': 'Carrée 4 places', 'forme': 'carre', 'capacite': 4},
        {'id': 'cpt-3', 'nom': 'Ronde 4 places', 'forme': 'rond', 'capacite': 4},
        {'id': 'cpt-4', 'nom': 'Rectangle 6 places', 'forme': 'rectangle', 'capacite': 6},
        {'id': 'cpt-5', 'nom': 'Rectangle 8 places', 'forme': 'rectangle', 'capacite': 8},
      ];
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantChartePlanTables(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createChartePlanTable(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.chartePlanTableNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateChartePlanTable(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.chartePlanTableUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> createConfigTable(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.configTableNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateConfigTable(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.configTableUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchDisponibiliteDate(String restaurantId, {String? date}) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(
        ApiConstants.tableDisponibiliteDate(restaurantId),
        queryParameters: date != null ? {'date': date} : null,
      );
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchDisponibiliteConvives(String restaurantId, {int? nbConvives}) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(
        ApiConstants.tableDisponibiliteConvives(restaurantId),
        queryParameters: nbConvives != null ? {'nbConvives': nbConvives} : null,
      );
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> generateQrCode(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.qrCodeGenerer, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchTypeSalles() async {
    if (_demo.isDemoMode) return [];
    try {
      final response = await _api.get(ApiConstants.typeSalles);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }
}
