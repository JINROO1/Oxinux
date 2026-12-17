import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/screens.dart';
import 'screens/local_shell.dart';
import 'state/app_state.dart';
import 'theme/bk_theme.dart';
import 'theme/bk_scroll_behavior.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  SharedPreferences? preferences;
  String? error;
  try {
    preferences = await SharedPreferences.getInstance();
  } catch (_) {
    error = 'No se pudieron cargar los ajustes. Los cambios no se guardarán.';
  }
  runApp(ProviderScope(
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      initialPersistenceErrorProvider.overrideWithValue(error),
    ],
    child: const OxinuxApp(),
  ));
}

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
        path: '/shell-local',
        builder: (context, state) => const BkLocalShell()),
    for (final route in [
      'splash',
      'onboarding',
      'motor',
      'instalar',
      'terminal',
      'apariencia',
      'distros',
      'ajustes',
    ])
      GoRoute(path: '/$route', builder: (context, state) => BkScreen(route)),
  ],
);

class OxinuxApp extends ConsumerWidget {
  const OxinuxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'BrowKnow',
      scrollBehavior: const BkScrollBehavior(),
      builder: (context, child) {
        final error = ref.watch(persistenceErrorProvider);
        return Column(children: [
          if (error != null)
            Material(
              color: BkTokens.warn,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(error,
                      style: const TextStyle(color: BkTokens.background)),
                ),
              ),
            ),
          Expanded(child: child ?? const SizedBox.shrink()),
        ]);
      },
      debugShowCheckedModeBanner: false,
      theme: buildBkTheme(ref.watch(tokensProvider)),
      themeAnimationDuration: const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: router,
    );
  }
}
