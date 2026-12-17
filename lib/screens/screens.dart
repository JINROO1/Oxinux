import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';
import 'appearance.dart';
import 'onboarding.dart';
import 'install.dart';
import 'splash.dart';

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
    return Scaffold(
      body: SafeArea(
        child: ListView(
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
                  onTap: () => ref.read(engineProvider.notifier).update(option),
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
              BkEngineBadge(engine: engine),
              const SizedBox(height: 12),
              const Text('Motor de ejecución'),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'proot', label: Text('proot')),
                  ButtonSegment(value: 'chroot', label: Text('chroot')),
                ],
                selected: {engine},
                onSelectionChanged: (value) =>
                    ref.read(engineProvider.notifier).update(value.first),
              ),
              if (engine == 'chroot')
                const Text('chroot requiere root verificado.',
                    style: TextStyle(color: BkTokens.warn)),
            ] else if (route == 'apariencia') ...[
              const BkAppearance(),
            ] else if (route == 'distros') ...[
              BkEngineBadge(engine: engine),
              const SizedBox(height: 12),
              const Text('La gestión de distros aún no está disponible.'),
              TextButton(
                onPressed: () => context.go('/motor'),
                child: const Text('Instalar nueva distro'),
              ),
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
                NavigationDestination(icon: Icon(Icons.tune), label: 'Ajustes'),
              ],
            ),
    );
  }
}
