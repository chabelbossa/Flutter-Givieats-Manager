import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';
import 'demo_data_source.dart';

class AssociationService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchAssociationPartenaires() async {
    if (_demo.isDemoMode) return DemoDataSource.associationPartenairesJson;
    try {
      final response = await _api.get(ApiConstants.associationPartenaires);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchAssociationPartenaireDetail(String id) async {
    if (_demo.isDemoMode) {
      final list = DemoDataSource.associationPartenairesJson;
      if (list.isEmpty) return null;
      return list.firstWhere((a) => a['id'] == id, orElse: () => list.first);
    }
    try {
      final response = await _api.get(ApiConstants.associationPartenaireDetail(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAssociationTakeEats() async {
    if (_demo.isDemoMode) return DemoDataSource.associationTakeEatsJson;
    try {
      final response = await _api.get(ApiConstants.associationTakeEats);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchAssociationTakeEatDetail(String id) async {
    if (_demo.isDemoMode) {
      final list = DemoDataSource.associationTakeEatsJson;
      if (list.isEmpty) return null;
      return list.firstWhere((a) => a['id'] == id, orElse: () => list.first);
    }
    try {
      final response = await _api.get(ApiConstants.associationTakeEatDetail(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchInfosChiffresCles() async {
    if (_demo.isDemoMode) return DemoDataSource.infosChiffresClesJson;
    try {
      final response = await _api.get(ApiConstants.infosChiffresCles);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchInfosStats() async {
    if (_demo.isDemoMode) return DemoDataSource.infosStatsJson;
    try {
      final response = await _api.get(ApiConstants.infosStats);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }
}
