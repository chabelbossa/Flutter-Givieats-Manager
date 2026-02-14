import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DemoModeService {
  static final DemoModeService _instance = DemoModeService._internal();
  factory DemoModeService() => _instance;
  DemoModeService._internal();

  static const String _key = 'giveats_demo_mode';
  bool _isDemoMode = false;

  bool get isDemoMode => _isDemoMode;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDemoMode = prefs.getBool(_key) ?? false;
  }

  Future<void> setDemoMode(bool value) async {
    _isDemoMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

class DemoModeNotifier extends StateNotifier<bool> {
  final DemoModeService _service = DemoModeService();

  DemoModeNotifier() : super(false) {
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    state = _service.isDemoMode;
  }

  Future<void> toggle() async {
    await _service.setDemoMode(!state);
    state = _service.isDemoMode;
  }

  Future<void> enable() async {
    await _service.setDemoMode(true);
    state = true;
  }

  Future<void> disable() async {
    await _service.setDemoMode(false);
    state = false;
  }
}

final demoModeProvider = StateNotifierProvider<DemoModeNotifier, bool>((ref) {
  return DemoModeNotifier();
});
