import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_provider.dart';
import '../providers/permission_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/demo_request_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/password_setup_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/splash/screens/splash_screen.dart';
import '../widgets/main_shell.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/orders/screens/orders_screen.dart';
import '../features/restaurant/screens/restaurant_screen.dart';
import '../features/menus/screens/menus_screen.dart';
import '../features/floor_plan/screens/floor_plan_screen.dart';
import '../features/promotions/screens/promotions_screen.dart';
import '../features/user_accounts/screens/user_accounts_screen.dart';
import '../features/client_data/screens/client_data_screen.dart';
import '../features/help_support/screens/help_support_screen.dart';
import '../features/mission/screens/mission_screen.dart';
import '../features/cagnotte/screens/cagnotte_screen.dart';
import '../features/aide_alimentaire/screens/aide_alimentaire_screen.dart';
import '../features/legal/screens/cgv_screen.dart';
import '../features/legal/screens/privacy_policy_screen.dart';
import '../features/legal/screens/mentions_legales_screen.dart';
import '../widgets/access_denied_screen.dart';
import '../widgets/permission_gate.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
    ref.listen<PermissionState>(permissionProvider, (_, __) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    // Set initial location to login - auth redirect will handle sending to dashboard if needed
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final permState = ref.read(permissionProvider);

      final isAuth = authState.status == AuthStatus.authenticated;
      // We don't check loading here because AppBootstrap handles it.
      // If we are here, auth is either authenticated or unauthenticated.
      
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/demo') ||
          state.matchedLocation.startsWith('/forgot-password') ||
          state.matchedLocation.startsWith('/setup-password') ||
          state.matchedLocation.startsWith('/cgv') ||
          state.matchedLocation.startsWith('/privacy') ||
          state.matchedLocation.startsWith('/mentions-legales');

      debugPrint('🔀 [ROUTER] redirect called - location: ${state.matchedLocation}, authStatus: ${authState.status}, isAuth: $isAuth');

      if (!isAuth && !isAuthRoute) { 
        debugPrint('🔀 [ROUTER] -> Not auth, redirecting to /login'); 
        return '/login'; 
      }

      if (isAuth && authState.needsOnboarding && state.matchedLocation != '/onboarding') {
        debugPrint('🔀 [ROUTER] -> Needs onboarding, redirecting to /onboarding');
        return '/onboarding';
      }

      if (isAuth && isAuthRoute) {
        // ... (rest of logic handles auth users trying to access login/public routes)
        final user = authState.user;
        if (user != null && user.isParentAccount) {
          debugPrint('🔀 [ROUTER] -> Parent account, redirecting to /dashboard');
          return '/dashboard';
        }
        if (permState.isLoaded) {
          final permNotifier = ref.read(permissionProvider.notifier);
          final firstRoute = permNotifier.getFirstAllowedRoute();
          debugPrint('🔀 [ROUTER] -> Auth on auth route, redirecting to ${firstRoute ?? '/commandes'}');
          return firstRoute ?? '/commandes';
        }
        debugPrint('🔀 [ROUTER] -> Auth on auth route, redirecting to /commandes');
        return '/commandes';
      }

      if (isAuth && permState.isLoaded && !isAuthRoute && state.matchedLocation != '/onboarding') {
        final permNotifier = ref.read(permissionProvider.notifier);
        if (!permNotifier.canAccessRoute(state.matchedLocation)) {
          final fallback = permNotifier.getFirstAllowedRoute();
          if (fallback != null && fallback != state.matchedLocation) {
             debugPrint('🔀 [ROUTER] -> No perm for ${state.matchedLocation}, redirecting to $fallback');
             return fallback;
          }
        }
      }

      // debugPrint('🔀 [ROUTER] -> No redirect needed');
      return null;
    },
    errorBuilder: (context, state) {
      debugPrint('❌ [ROUTER] Error: ${state.error}');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Une erreur de navigation est survenue"),
              Text(state.error.toString(), style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text("Retour à l'accueil"),
              ),
            ],
          ),
        ),
      );
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => '/login',
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) {
          debugPrint('🛤️ [ROUTE] Building /splash widget');
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          debugPrint('🛤️ [ROUTE] Building /login widget');
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: '/demo',
        builder: (context, state) => const DemoRequestScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/setup-password',
        builder: (context, state) => const PasswordSetupScreen(),
      ),
      GoRoute(
        path: '/cgv',
        builder: (context, state) => const CgvScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/mentions-legales',
        builder: (context, state) => const MentionsLegalesScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(
          child: PermissionGate(
            routePath: state.matchedLocation,
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/commandes',
            pageBuilder: (context, state) {
              final type = state.uri.queryParameters['type'];
              final date = state.uri.queryParameters['date'];
              final time = state.uri.queryParameters['time'];
              return NoTransitionPage(
                child: OrdersScreen(initialType: type, initialDate: date, initialTime: time),
              );
            },
          ),
          GoRoute(
            path: '/restaurant',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RestaurantScreen(),
            ),
          ),
          GoRoute(
            path: '/menus',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MenusScreen(),
            ),
          ),
          GoRoute(
            path: '/plan-de-table',
            pageBuilder: (context, state) {
              DateTime? initialDate;
              String? initialService;
              final dateParam = state.uri.queryParameters['date'];
              final timeParam = state.uri.queryParameters['time'];
              final assignMode = state.uri.queryParameters['assignMode'] == 'true';
              final assignOrderId = state.uri.queryParameters['assignOrderId'];
              final assignClient = state.uri.queryParameters['assignClient'];
              final assignConvives = int.tryParse(state.uri.queryParameters['assignConvives'] ?? '');
              if (dateParam != null) initialDate = DateTime.tryParse(dateParam);
              if (timeParam != null) initialService = timeParam;
              return NoTransitionPage(
                child: FloorPlanScreen(
                  initialDate: initialDate,
                  initialService: initialService,
                  initialAssignMode: assignMode,
                  assignOrderId: assignOrderId,
                  assignClient: assignClient,
                  assignConvives: assignConvives,
                ),
              );
            },
          ),
          GoRoute(
            path: '/promotions',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PromotionsScreen(),
            ),
          ),
          GoRoute(
            path: '/comptes',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: UserAccountsScreen(),
            ),
          ),
          GoRoute(
            path: '/clients',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ClientDataScreen(),
            ),
          ),
          GoRoute(
            path: '/aide',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HelpSupportScreen(),
            ),
          ),
          GoRoute(
            path: '/mission',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MissionScreen(),
            ),
          ),
          GoRoute(
            path: '/cagnotte',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CagnotteScreen(),
            ),
          ),
          GoRoute(
            path: '/aide-alimentaire',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AideAlimentaireScreen(),
            ),
          ),
          GoRoute(
            path: '/acces-refuse',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AccessDeniedScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
