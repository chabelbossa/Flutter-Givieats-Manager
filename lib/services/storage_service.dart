import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: StorageKeys.authToken, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: StorageKeys.authToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: StorageKeys.refreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: StorageKeys.refreshToken);
  }

  Future<void> clearAuth() async {
    await _secureStorage.delete(key: StorageKeys.authToken);
    await _secureStorage.delete(key: StorageKeys.refreshToken);
    await _secureStorage.delete(key: StorageKeys.userId);
  }

  bool get isOnboarded => _prefs?.getBool(StorageKeys.onboarded) ?? false;

  Future<void> setOnboarded(bool value) async {
    await _prefs?.setBool(StorageKeys.onboarded, value);
  }

  String get locale => _prefs?.getString(StorageKeys.locale) ?? 'fr';

  Future<void> setLocale(String locale) async {
    await _prefs?.setString(StorageKeys.locale, locale);
  }

  Future<void> saveRestaurantId(String id) async {
    await _prefs?.setString(StorageKeys.restaurantId, id);
  }

  Future<String?> getRestaurantId() async {
    return _prefs?.getString(StorageKeys.restaurantId);
  }

  String? get restaurantId => _prefs?.getString(StorageKeys.restaurantId);
}
