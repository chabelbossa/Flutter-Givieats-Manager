import '../config/constants.dart';
import '../models/restaurant.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class RestaurantService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<Restaurant>> fetchRestaurants() async {
    if (_demo.isDemoMode) {
      return [DemoDataSource.demoRestaurant];
    }
    try {
      final response = await _api.get(ApiConstants.listingRestaurants);
      return _api.parseCollection(response.data, Restaurant.fromJson);
    } catch (_) {
      return [];
    }
  }

  Future<Restaurant?> fetchRestaurantDetails(String id) async {
    if (_demo.isDemoMode) {
      return DemoDataSource.demoRestaurant;
    }
    try {
      final response = await _api.get(ApiConstants.restaurantDetails(id));
      return Restaurant.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<Restaurant?> createRestaurant(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return DemoDataSource.demoRestaurant;
    try {
      final response = await _api.post(ApiConstants.restaurantNew, data: data);
      return Restaurant.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<Restaurant?> onboarding(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return DemoDataSource.demoRestaurant;
    try {
      final response = await _api.post(ApiConstants.restaurantOnboarding, data: data);
      return Restaurant.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchEstablishment(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.establishmentSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantEstablishment(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateEstablishment(String id, dynamic data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.restaurantEstablishment(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchTimetable(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.timetableSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantTimetable(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateTimetable(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantTimetable(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchOrderSettings(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.orderSettingsData;
    try {
      final response = await _api.get(ApiConstants.restaurantOrders(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateOrderSettings(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantOrders(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchInformations(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.informationsSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantInformations(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateInformations(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantInformations(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchTeamSettings(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.teamSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantTeam(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateTeamSettings(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantTeam(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchFeedbackSettings(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.feedbackSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantFeedback(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateFeedbackSettings(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantFeedback(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchPaymentSettings(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.paymentSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantPayment(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updatePaymentSettings(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantPayment(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchInvoiceSettings(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.invoiceSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantInvoice(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateInvoiceSettings(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantInvoice(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchSepaMandate(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.paymentSettings;
    try {
      final response = await _api.get(ApiConstants.restaurantSepaMandate(id));
      if (response.data is Map<String, dynamic>) {
        return response.data;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createSepaMandate(String id) async {
    if (_demo.isDemoMode) return {'message': 'Mode démo - SEPA simulé'};
    try {
      final response = await _api.post(ApiConstants.restaurantSepaCreate(id));
      if (response.data is Map<String, dynamic>) {
        return response.data;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchFidelityProgram(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.fidelitySettings;
    try {
      final response = await _api.get(ApiConstants.restaurantFidelityProgram(id));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> toggleFidelityProgram(String id) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.restaurantFidelityToggle(id));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchCommentairesStats(String restaurantId) async {
    if (_demo.isDemoMode) return DemoDataSource.commentairesStats;
    try {
      final response = await _api.get(ApiConstants.restaurantCommentairesStats(restaurantId));
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchCommentaires(String restaurantId) async {
    if (_demo.isDemoMode) return DemoDataSource.commentaires;
    try {
      final response = await _api.get(ApiConstants.restaurantCommentaires(restaurantId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchTags(String restaurantId) async {
    if (_demo.isDemoMode) return [];
    try {
      final response = await _api.get(ApiConstants.restaurantTags(restaurantId));
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchRestaurantTypes() async {
    if (_demo.isDemoMode) return DemoDataSource.restaurantTypes;
    try {
      final response = await _api.get(ApiConstants.typeRestaurants);
      return _api.parseCollection(response.data, (json) => json);
    } catch (_) {
      return [];
    }
  }
}
