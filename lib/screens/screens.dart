import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';
import 'appearance.dart';
import 'distro_overview.dart';
import 'settings.dart';
import 'onboarding.dart';
import 'install.dart';
import 'splash.dart';
import 'terminal_unavailable.dart';

/// Initial navigation shell; no installation or terminal operation is simulated.
class BkScreen extends ConsumerWidget {
  const BkScreen(this.route, {super.key});
  final String route;

  static const tabs = ['terminal', 'distros', 'apariencia', 'ajustes'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (route == 'onboarding') return const BkOnboarding();
    if (route == 'splash') return const BkSplash();
    final engine = ref.watch(engineProvider);
    final theme = Theme.of(context);
    final index = tabs.indexOf(route);
    final titles = {
      'splash': 'BROWKNOW',
      'onboarding': 'Linux real, en tu bolsillo.',
      'motor': 'Elige cómo ejecutar',
      'instalar': 'Instalar BrowKnow Linux',
      'terminal': 'Terminal',
      'apariencia': 'Apariencia',
      'distros': 'Tus sistemas',
      'ajustes': 'Ajustes',
    };
    final previous = route == 'instalar'
        ? '/motor'
        : route == 'motor'
            ? '/onboarding'
            : null;
    return PopScope<Object?>(
      canPop: previous == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && previous != null) context.go(previous);
      },
      child: Scaffold(
        body: SafeArea(
          child: route == 'terminal'
              ? BkTerminalUnavailable(engine: engine)
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text('// ${route.toUpperCase()}',
                        style: TextStyle(color: theme.colorScheme.primary)),
                    const SizedBox(height: 8),
                    Text(titles[route]!, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 24),
                    if (route == 'motor') ...[
                      const Text('Podrás cambiarlo luego en Ajustes → Núcleo.'),
                      const SizedBox(height: 16),
                      for (final option in ['proot', 'chroot']) ...[
                        BkEngineCard(
                          name: option,
                          selected: engine == option,
                          onTap: () =>
                              ref.read(engineProvider.notifier).update(option),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (engine == 'chroot') ...[
                        const Text(
                          'chroot necesita root verificado. Se comprobará con su antes de instalar.',
                          style: TextStyle(color: BkTokens.warn),
                        ),
                        const SizedBox(height: 12),
                      ],
                      BkPrimaryButton(
                        label: 'Continuar con $engine',
                        onPressed: () => context.go('/instalar'),
                      ),
                    ] else if (route == 'instalar') ...[
                      BkInstall(engine: engine),
                    ] else if (route == 'ajustes') ...[
                      const BkSettings(),
                    ] else if (route == 'apariencia') ...[
                      const BkAppearance(),
                    ] else if (route == 'distros') ...[
                      BkDistroOverview(engine: engine),
                    ] else ...[
                      BkEngineBadge(engine: engine),
                      const SizedBox(height: 12),
                      const Text(
                          'La terminal aún no está disponible: falta el núcleo Rust.'),
                    ],
                  ],
                ),
        ),
        bottomNavigationBar: index < 0
            ? null
            : NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (value) => context.go('/${tabs[value]}'),
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.terminal), label: 'Terminal'),
                  NavigationDestination(
                      icon: Icon(Icons.folder_outlined), label: 'Distros'),
                  NavigationDestination(
                      icon: Icon(Icons.palette_outlined), label: 'Temas'),
                  NavigationDestination(
                      icon: Icon(Icons.tune), label: 'Ajustes'),
                ],
              ),
      ),
    );
  }
}
