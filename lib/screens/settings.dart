import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

class BkSettings extends ConsumerWidget {
  const BkSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(engineProvider);
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SettingsCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.memory, color: tokens.seed.accent),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('bk-core',
                    style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontWeight: FontWeight.w700)),
                Text('NÚCLEO NO DISPONIBLE',
                    style: TextStyle(
                        color: BkTokens.muted,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10 * tokens.fs)),
              ])),
          const Icon(Icons.warning_amber_rounded, color: BkTokens.warn),
        ]),
        const SizedBox(height: 16),
        const Text(
            'Las métricas y el estado de FFI estarán disponibles al conectar el núcleo.',
            style: TextStyle(color: BkTokens.muted)),
      ])),
      const SizedBox(height: 16),
      _SettingsCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ENERGÍA Y SERVICIO',
            style: TextStyle(
                color: BkTokens.muted,
                fontFamily: 'JetBrainsMono',
                fontSize: 10 * tokens.fs)),
        const SizedBox(height: 8),
        const Text(
            'Wake-lock, ahorro de batería y autoinicio aún no están disponibles.',
            style: TextStyle(color: BkTokens.muted)),
      ])),
      const SizedBox(height: 16),
      const Text('Motor de ejecución'),
      const SizedBox(height: 8),
      BkEngineBadge(engine: engine),
      const SizedBox(height: 8),
      SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'proot', label: Text('proot')),
              ButtonSegment(value: 'chroot', label: Text('chroot')),
            ],
            selected: {engine},
            onSelectionChanged: (value) =>
                ref.read(engineProvider.notifier).update(value.first),
          )),
      if (engine == 'chroot') ...[
        const SizedBox(height: 8),
        const Text('chroot requiere root verificado.',
            style: TextStyle(color: BkTokens.warn)),
      ],
      const SizedBox(height: 16),
      _SettingsCard(
          danger: true,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Zona de peligro',
                style: TextStyle(
                    color: BkTokens.error, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
                'La eliminación estará disponible cuando el núcleo pueda gestionar el rootfs.',
                style: TextStyle(color: BkTokens.muted)),
            const SizedBox(height: 8),
            const SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: null,
                    child: Text('Eliminar rootfs de BrowKnow'))),
          ])),
      const SizedBox(height: 16),
      const Center(
          child: Text('UI Flutter · núcleo Rust',
              style: TextStyle(color: BkTokens.muted))),
    ]);
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.danger = false});
  final Widget child;
  final bool danger;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BkTokens.surface,
          border: Border.all(
              color: danger
                  ? BkTokens.error.withValues(alpha: .4)
                  : BkTokens.border),
          borderRadius: BorderRadius.circular(BkTokens.radius),
        ),
        child: child,
      );
}
