import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/translations.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';
import 'storage_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final bool needsOnboarding;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.needsOnboarding = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool? needsOnboarding,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      needsOnboarding: needsOnboarding ?? this.needsOnboarding,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api = ApiClient();
  final StorageService _storage = StorageService();
  final DemoModeService _demoService = DemoModeService();

  AuthNotifier() : super(const AuthState()) {
    debugPrint('🔐 [AUTH] AuthNotifier created');
    _init();
  }

  Future<void> _init() async {
    debugPrint('🔐 [AUTH] _init() started');
    try {
      state = state.copyWith(status: AuthStatus.loading);
      debugPrint('🔐 [AUTH] Status set to loading');
      
      await _storage.init();
      debugPrint('🔐 [AUTH] Storage initialized');
      
      await _demoService.init();
      debugPrint('🔐 [AUTH] DemoService initialized, isDemoMode: ${_demoService.isDemoMode}');

      if (_demoService.isDemoMode) {
        debugPrint('🔐 [AUTH] Demo mode active, setting demo user');
        _api.setRestaurantId(DemoDataSource.restaurantId);
        state = AuthState(
          status: AuthStatus.authenticated,
          user: DemoDataSource.demoUser,
          needsOnboarding: false,
        );
        debugPrint('🔐 [AUTH] Demo auth complete');
        return;
      }

      debugPrint('🔐 [AUTH] Calling _api.init()...');
      await _api.init();
      debugPrint('🔐 [AUTH] API initialized, isAuthenticated: ${_api.isAuthenticated}');

      if (_api.isAuthenticated) {
        final user = _api.currentUser;
        final shouldOnboard = !_storage.isOnboarded && (user?.isParentAccount ?? true);
        debugPrint('🔐 [AUTH] User: ${user?.email}, shouldOnboard: $shouldOnboard');
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          needsOnboarding: shouldOnboard,
        );
      } else {
        debugPrint('🔐 [AUTH] Not authenticated, setting unauthenticated');
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
      debugPrint('🔐 [AUTH] _init() complete, final status: ${state.status}');
    } catch (e, stack) {
      debugPrint('💥 [AUTH] Error in _init: $e');
      debugPrint('💥 [AUTH] Stack: $stack');
      state = AuthState(status: AuthStatus.error, errorMessage: e.toString());
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final success = await _api.login(email, password);
      if (success) {
        final user = _api.currentUser;
        final shouldOnboard = !_storage.isOnboarded && (user?.isParentAccount ?? true);
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          needsOnboarding: shouldOnboard,
        );
        return true;
      } else {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: AppTranslations.get('invalid_credentials'),
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> loginDemo() async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    await _demoService.setDemoMode(true);
    _api.setRestaurantId(DemoDataSource.restaurantId);
    state = AuthState(
      status: AuthStatus.authenticated,
      user: DemoDataSource.demoUser,
      needsOnboarding: false,
    );
    return true;
  }

  Future<void> logout() async {
    final wasDemo = _demoService.isDemoMode;
    if (wasDemo) {
      await _demoService.setDemoMode(false);
    } else {
      await _api.logout();
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void completeOnboarding() async {
    await _storage.setOnboarded(true);
    state = state.copyWith(needsOnboarding: false);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
