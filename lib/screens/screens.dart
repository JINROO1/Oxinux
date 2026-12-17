import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

/// Initial navigation shell; no installation or terminal operation is simulated.
class BkScreen extends ConsumerWidget {
  const BkScreen(this.route, {super.key});
  final String route;

  static const tabs = ['terminal', 'distros', 'apariencia', 'ajustes'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            if (route == 'splash') ...[
              const Text(
                  'El núcleo Rust y el bridge aún no están disponibles.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/onboarding'),
                child: const Text('Continuar'),
              ),
            ] else if (route == 'onboarding') ...[
              const Text('BrowKnow Linux · proot sin root · chroot nativo'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/motor'),
                child: const Text('Comenzar'),
              ),
              TextButton(
                onPressed: () => context.go('/distros'),
                child: const Text('Ya tengo una distro'),
              ),
            ] else if (route == 'motor') ...[
              const Text('Podrás cambiarlo luego en Ajustes → Núcleo.'),
              const SizedBox(height: 16),
              for (final option in ['proot', 'chroot']) ...[
                BkEngineCard(
                  name: option,
                  selected: engine == option,
                  onTap: () => ref.read(engineProvider.notifier).state = option,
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
            ] else if (route == 'ajustes') ...[
              const Text('Motor de ejecución'),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'proot', label: Text('proot')),
                  ButtonSegment(value: 'chroot', label: Text('chroot')),
                ],
                selected: {engine},
                onSelectionChanged: (value) =>
                    ref.read(engineProvider.notifier).state = value.first,
              ),
              if (engine == 'chroot')
                const Text('chroot requiere root verificado.',
                    style: TextStyle(color: BkTokens.warn)),
            ] else if (route == 'apariencia') ...[
              for (final seed in BkSeed.all)
                ListTile(
                  leading: CircleAvatar(backgroundColor: seed.accent),
                  title: Text(seed.name),
                  selected: ref.watch(tokensProvider).seed.name == seed.name,
                  onTap: () => ref.read(tokensProvider.notifier).state =
                      ref.read(tokensProvider).copyWith(seed: seed),
                ),
            ] else if (route == 'distros') ...[
              const Text('La gestión de distros aún no está disponible.'),
              TextButton(
                onPressed: () => context.go('/motor'),
                child: const Text('Instalar nueva distro'),
              ),
            ] else ...[
              Text('Motor seleccionado: $engine'),
              const SizedBox(height: 8),
              Text(route == 'terminal'
                  ? 'La terminal aún no está disponible: falta el núcleo Rust.'
                  : 'La instalación aún no está disponible: falta el núcleo Rust y el manifiesto verificado.'),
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
