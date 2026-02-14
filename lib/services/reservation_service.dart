import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';

class ReservationService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<Map<String, dynamic>?> createReservationSansPlats(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.reservationNew, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createReservationAvecPlats(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.reservationAvecPlats, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createReservationPresentielle(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return {'id': 'demo', 'success': true};
    try {
      final response = await _api.post(ApiConstants.reservationPresentielle, data: data);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<bool> ajouterPlats(String reservationId, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.reservationAjouterPlats(reservationId), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> dupliquerCommande(String reservationId, String commandeId) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.reservationDupliquer(reservationId, commandeId));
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
}
