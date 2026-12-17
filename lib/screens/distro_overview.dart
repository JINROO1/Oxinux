import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

class BkDistroOverview extends StatelessWidget {
  const BkDistroOverview({super.key, required this.engine});
  final String engine;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BkTokens.surface,
          border: Border.all(color: BkTokens.border),
          borderRadius: BorderRadius.circular(BkTokens.radius),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ALMACENAMIENTO',
              style: TextStyle(
                  color: BkTokens.muted,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10 * tokens.fs,
                  letterSpacing: 1.2)),
          const SizedBox(height: 12),
          const Text('Datos no disponibles',
              style: TextStyle(color: BkTokens.muted)),
          const SizedBox(height: 6),
          const Text('El núcleo aún no puede consultar el almacenamiento.'),
        ]),
      ),
      const SizedBox(height: 16),
      BkEngineBadge(engine: engine),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: BkTokens.surface,
          border: Border.all(color: BkTokens.border),
          borderRadius: BorderRadius.circular(BkTokens.radius),
        ),
        child: Column(children: [
          Icon(Icons.folder_open_outlined, size: 36, color: tokens.seed.accent),
          const SizedBox(height: 12),
          Text('Distros no disponibles',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
              'Todavía no se pueden consultar las distros. La gestión requiere el núcleo Rust.',
              textAlign: TextAlign.center,
              style: TextStyle(color: BkTokens.muted)),
        ]),
      ),
      const SizedBox(height: 16),
      SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.go('/motor'),
            icon: const Icon(Icons.add),
            label: const Text('Instalar nueva distro'),
          )),
    ]);
  }
}
