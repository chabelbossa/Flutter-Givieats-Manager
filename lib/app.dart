import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'config/translations.dart';
import 'routes/app_router.dart';

class GiveatsApp extends ConsumerWidget {
  const GiveatsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🏗️ [APP] GiveatsApp.build() called');
    
    try {
      final router = ref.watch(appRouterProvider);
      debugPrint('🏗️ [APP] Router obtained');
      
      final lang = ref.watch(languageProvider);
      debugPrint('🏗️ [APP] Language: $lang');

      final localeMap = {
        'FR': const Locale('fr', 'FR'),
        'EN': const Locale('en', 'US'),
        'ES': const Locale('es', 'ES'),
        'ZH': const Locale('zh', 'CN'),
        'AR': const Locale('ar', 'SA'),
        'PT': const Locale('pt', 'PT'),
        'DE': const Locale('de', 'DE'),
        'IT': const Locale('it', 'IT'),
      };

      debugPrint('🏗️ [APP] About to return MaterialApp.router');
      return MaterialApp.router(
        title: 'Giveats Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: router,
        locale: localeMap[lang] ?? const Locale('fr', 'FR'),
        builder: (context, child) {
          debugPrint('🏗️ [APP] MaterialApp builder called, child is ${child != null ? "NOT null" : "NULL"}');
          return child ?? const SizedBox.shrink();
        },
      );
    } catch (e, stack) {
      debugPrint('💥 [APP] Error in build: $e');
      debugPrint('💥 [APP] Stack: $stack');
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error: $e', style: const TextStyle(color: Colors.red)),
          ),
        ),
      );
    }
  }
}
