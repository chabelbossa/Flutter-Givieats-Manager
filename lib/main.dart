import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_bootstrap.dart';

void main() async {
  debugPrint('🚀 [MAIN] main() called');
  
  // Catch all Flutter errors
  FlutterError.onError = (details) {
    debugPrint('❌ [FLUTTER_ERROR] ${details.exception}');
    debugPrint('❌ [FLUTTER_ERROR] ${details.stack}');
  };

  // Catch all async errors
  runZonedGuarded(() async {
    debugPrint('🚀 [MAIN] Inside runZonedGuarded');

    WidgetsFlutterBinding.ensureInitialized();
    debugPrint('🚀 [MAIN] WidgetsFlutterBinding initialized');

    // Use bundled fonts - all individual weight files are in assets/fonts/
    GoogleFonts.config.allowRuntimeFetching = false;
    debugPrint('🚀 [MAIN] GoogleFonts runtime fetching disabled');

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    debugPrint('🚀 [MAIN] Orientations set');

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    debugPrint('🚀 [MAIN] SystemUI overlay set');

    debugPrint('🚀 [MAIN] About to call runApp()');
    runApp(const ProviderScope(child: AppBootstrap()));
    debugPrint('🚀 [MAIN] runApp() called successfully');
  }, (error, stackTrace) {
    debugPrint('💥 [ZONE_ERROR] Uncaught error: $error');
    debugPrint('💥 [ZONE_ERROR] Stack: $stackTrace');
  });
}
