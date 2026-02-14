import '../config/constants.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';

class LegalService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<String?> fetchCgv() async {
    if (_demo.isDemoMode) return 'Conditions générales de démonstration.';
    try {
      final response = await _api.get(LegalEndpoints.cgv);
      return _extractContent(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<String?> fetchMentionsLegales() async {
    if (_demo.isDemoMode) return 'Conditions générales de démonstration.';
    try {
      final response = await _api.get(LegalEndpoints.mentionsLegales);
      return _extractContent(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<String?> fetchPolitiqueConfidentialite() async {
    if (_demo.isDemoMode) return 'Conditions générales de démonstration.';
    try {
      final response = await _api.get(LegalEndpoints.politiqueConfidentialite);
      return _extractContent(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, String>?> fetchLegalVersions() async {
    if (_demo.isDemoMode) return {'cgv_version': '1.0', 'privacy_version': '1.0'};
    try {
      final response = await _api.get('/pages-legales/versions');
      final data = response.data;
      if (data is Map) {
        return {
          'cgv_version': (data['cgv_version'] ?? data['cgvVersion'] ?? '').toString(),
          'privacy_version': (data['privacy_version'] ?? data['privacyVersion'] ?? '').toString(),
        };
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> acceptLegalTerms(String restaurantId) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post('/pages-legales/accept', data: {
        'restaurantId': restaurantId,
        'acceptedAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  String? _extractContent(dynamic data) {
    if (data == null) return null;
    if (data is String) return data;
    if (data is Map) {
      return (data['contenu'] ?? data['content'] ?? data['texte'] ?? data['text'] ?? data['body'])?.toString();
    }
    return data.toString();
  }
}
