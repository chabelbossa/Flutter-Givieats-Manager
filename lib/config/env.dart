import 'package:flutter/foundation.dart';

enum Environment { development, staging, production }

class Env {
  static const String appVersion = '1.0.0';

  static Environment _current = Environment.production;

  static Environment get current => _current;
  static bool get isDev => _current == Environment.development;
  static bool get isStaging => _current == Environment.staging;
  static bool get isProd => _current == Environment.production;

  static bool get isDebug => kDebugMode;

  static bool _mockEnabled = false;

  static bool get useMockData {
    assert(() {
      if (!kDebugMode && _mockEnabled) {
        throw Exception('Mock data interdit en production');
      }
      return true;
    }());
    return kDebugMode && _mockEnabled;
  }

  static void enableMock(bool enable) {
    assert(() {
      if (!kDebugMode && enable) {
        throw Exception('Mock data interdit en production');
      }
      return true;
    }());
    if (kDebugMode) {
      _mockEnabled = enable;
    }
  }

  static void init(Environment env) {
    _current = env;
  }

  static String get baseUrl {
    switch (_current) {
      case Environment.development:
        return 'https://demo.admin.giveats.fr/api';
      case Environment.staging:
        return 'https://demo.admin.giveats.fr/api';
      case Environment.production:
        return 'https://admin.giveats.fr/api';
    }
  }

  static String get mercureUrl {
    switch (_current) {
      case Environment.development:
        return 'https://demo.admin.giveats.fr/.well-known/mercure';
      case Environment.staging:
        return 'https://demo.admin.giveats.fr/.well-known/mercure';
      case Environment.production:
        return 'https://admin.giveats.fr/.well-known/mercure';
    }
  }

  static bool get enableDebugLogs => kDebugMode || !isProd;
}
