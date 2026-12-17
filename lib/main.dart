import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/screens.dart';
import 'state/app_state.dart';
import 'theme/bk_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const ProviderScope(child: OxinuxApp()));
}

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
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
      debugShowCheckedModeBanner: false,
      theme: buildBkTheme(ref.watch(tokensProvider)),
      themeAnimationDuration: const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: router,
    );
  }
}
