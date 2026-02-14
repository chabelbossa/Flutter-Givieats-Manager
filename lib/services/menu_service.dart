import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class MenuService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Map<String, dynamic>>> fetchMenus({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.menuRestaurantsJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantMenus(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchMenuDetail(String restaurantId, String id) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.menuRestaurantsJson.firstWhere((m) => m['id'] == id, orElse: () => DemoDataSource.menuRestaurantsJson.first);
    }
    try {
      final response = await _api.get(ApiConstants.restaurantMenuDetail(restaurantId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createMenu(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo_new', ...data};
    try {
      final response = await _api.post(ApiConstants.menuNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateMenu(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.menuUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteMenu(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.menuDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleMenuVisibility(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.menuSetOnOrOff(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchCategories({String? restaurantId}) async {
    if (_demo.isDemoMode) return DemoDataSource.menuCategoriesJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantCategories(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createCategory(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo_cat', ...data};
    try {
      final response = await _api.post(ApiConstants.categoryNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateCategory(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.categoryUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.categoryDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchMenuElements({String? restaurantId, int page = 1, int itemsPerPage = 50}) async {
    if (_demo.isDemoMode) return DemoDataSource.menuItemsJson;
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(
        ApiConstants.restaurantMenuElements(restId),
        queryParameters: {'page': page, 'itemsPerPage': itemsPerPage},
      );
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchMenuElementDetail(String restaurantId, String id) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.menuItemsJson.firstWhere((m) => m['id'] == id, orElse: () => DemoDataSource.menuItemsJson.first);
    }
    try {
      final response = await _api.get(ApiConstants.restaurantMenuElementDetail(restaurantId, id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createMenuElement(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo_elem', ...data};
    try {
      final response = await _api.post(ApiConstants.menuElementNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateMenuElement(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.menuElementUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateMenuElementFiles(String id, String filePath) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.uploadPatch(ApiConstants.menuElementUpdateFiles(id), filePath);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleMenuElement(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.menuElementSetOnOrOff(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchMenuElementExtras(String platId) async {
    if (_demo.isDemoMode) return [];
    try {
      final response = await _api.get(ApiConstants.menuElementExtras(platId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchExtras({String? restaurantId}) async {
    if (_demo.isDemoMode) return [];
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantExtras(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createExtra(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo_extra', ...data};
    try {
      final response = await _api.post(ApiConstants.extraNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateExtra(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.extraUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteExtra(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.extraDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleExtra(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.extraSetOnOrOff(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchGroupeExtras({String? restaurantId}) async {
    if (_demo.isDemoMode) return [];
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantGroupeExtras(restId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createGroupeExtra(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo_grp', ...data};
    try {
      final response = await _api.post(ApiConstants.groupeExtraNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateGroupeExtra(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.groupeExtraUpdatePatch(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteGroupeExtra(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.delete(ApiConstants.groupeExtraDelete(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllergenes() async {
    if (_demo.isDemoMode) {
      return [
        {'id': '1', 'nom': 'Gluten'}, {'id': '2', 'nom': 'Lait'},
        {'id': '3', 'nom': 'Oeufs'}, {'id': '4', 'nom': 'Poisson'},
        {'id': '5', 'nom': 'Fruits à coques'}, {'id': '6', 'nom': 'Arachides'},
        {'id': '7', 'nom': 'Soja'}, {'id': '8', 'nom': 'Céleri'},
      ];
    }
    try {
      final response = await _api.get(ApiConstants.allergenes);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchTypePlats() async {
    if (_demo.isDemoMode) {
      return [
        {'id': '1', 'nom': 'Entrée'}, {'id': '2', 'nom': 'Plat'},
        {'id': '3', 'nom': 'Dessert'}, {'id': '4', 'nom': 'Boisson'},
      ];
    }
    try {
      final response = await _api.get(ApiConstants.typePlats);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }
}
