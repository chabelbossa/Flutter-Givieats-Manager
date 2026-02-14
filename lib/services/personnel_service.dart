import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class PersonnelService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchPersonnels({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.teamSettings['personnels'] as List<Map<String, dynamic>>;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantPersonnels(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchPersonnelsOnline({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.teamSettings['personnels'] as List<Map<String, dynamic>>;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantPersonnelsOnline(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchPersonnelDetail(String restaurantId, String id) async {
    if (_demo.isDemoMode) {
      final personnels = DemoDataSource.teamSettings['personnels'] as List<Map<String, dynamic>>;
      return personnels.firstWhere((p) => p['id'].toString() == id, orElse: () => personnels.first);
    }
    try {
      final response = await _api.get(ApiConstants.restaurantPersonnelDetail(restaurantId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createPersonnel(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {...data, 'id': 'demo-new-${DateTime.now().millisecondsSinceEpoch}'};
    try {
      final response = await _api.post(ApiConstants.personnelNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updatePersonnel(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.personnelUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePersonnel(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.personnelDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> uploadPersonnelPhoto(String id, String filePath) async {
    if (_demo.isDemoMode) return 'https://demo.giveats.fr/demo-photo.jpg';
    try {
      final response = await _api.uploadPatch(ApiConstants.personnelUpdatePhoto(id), filePath);
      final data = response.data;
      if (data is Map) {
        return (data['photo'] ?? data['photoUrl'] ?? data['avatar'] ?? data['contentUrl'] ?? '').toString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> publishPersonnel(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.personnelPublish(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchRoles({String? restaurantId}) async {
    if (_demo.isDemoMode) return [
      {'id': 'role-1', 'nom': 'Directeur', 'permissions': {}},
      {'id': 'role-2', 'nom': 'Gérant', 'permissions': {}},
      {'id': 'role-3', 'nom': 'Serveur', 'permissions': {}},
    ];
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantRoles(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createRole(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {...data, 'id': 'demo-role-${DateTime.now().millisecondsSinceEpoch}'};
    try {
      final response = await _api.post(ApiConstants.roleNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateRole(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.roleUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }
}
