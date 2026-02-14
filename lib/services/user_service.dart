import '../config/constants.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';
import 'demo_data_source.dart';

class UserService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<User?> fetchCurrentUser() async {
    if (_demo.isDemoMode) return DemoDataSource.demoUser;
    try {
      final response = await _api.get(ApiConstants.meEndpoint);
      return User.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<User?> fetchUserDetails(String id) async {
    if (_demo.isDemoMode) return DemoDataSource.demoUser;
    try {
      final response = await _api.get(ApiConstants.userDetails(id));
      return User.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateUser(String id, Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.userUpdate(id), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestDemo(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.demoRequestEndpoint, data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.forgotPasswordEndpoint, data: {'email': email});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> resetPassword(String token, String password) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post('${ApiConstants.forgotPasswordEndpoint}$token', data: {'password': password});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> changePassword(String userId, String newPassword) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.patch(ApiConstants.userUpdate(userId), data: {'password': newPassword});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    if (_demo.isDemoMode) return true;
    try {
      await _api.post(ApiConstants.registerEndpoint, data: data);
      return true;
    } catch (_) {
      return false;
    }
  }
}
