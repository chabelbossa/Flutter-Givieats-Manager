import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:giveats_takeats/config/theme.dart';
import 'package:giveats_takeats/features/splash/screens/splash_screen.dart';
import 'package:giveats_takeats/services/auth_provider.dart';
import 'package:giveats_takeats/providers/permission_provider.dart';
import 'package:giveats_takeats/app.dart';

class AppBootstrap extends ConsumerStatefulWidget {
  const AppBootstrap({super.key});

  @override
  ConsumerState<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends ConsumerState<AppBootstrap> {
  @override
  void initState() {
    super.initState();
    // Use listenManual to guarantee we catch state changes regardless of build cycle
    ref.listenManual(authProvider, (previous, next) {
      debugPrint('👂 [BOOTSTRAP] Auth changed (initState listener): ${previous?.status} -> ${next.status}. Calling setState.');
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final permState = ref.watch(permissionProvider);
    
    debugPrint('🚀 [BOOTSTRAP] Build. Auth: ${authState.status}, PermLoaded: ${permState.isLoaded}');

    // Helper to determine if we are still initializing
    final bool isInitializing = authState.status == AuthStatus.initial ||
        authState.status == AuthStatus.loading ||
        (authState.status == AuthStatus.authenticated && !permState.isLoaded);

    if (isInitializing) {
      debugPrint('🚀 [BOOTSTRAP] Showing SplashScreen...');
      return MaterialApp(
        title: 'Giveats Manager Loading',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      );
    }

    debugPrint('🚀 [BOOTSTRAP] Initialization complete. Switching to GiveatsApp.');
    return const GiveatsApp();
  }
}
