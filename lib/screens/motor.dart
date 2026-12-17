import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

class BkMotorBody extends ConsumerWidget {
  const BkMotorBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(engineProvider);
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 28).clamp(0, double.infinity),
          ),
          child: IntrinsicHeight(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('// PASO 1 · MOTOR',
                      style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5 * tokens.fs,
                          letterSpacing: 1.9,
                          color: tokens.seed.accent,
                          shadows: [
                            Shadow(
                                color:
                                    tokens.seed.accent.withValues(alpha: .55),
                                blurRadius: 6)
                          ])),
                  const SizedBox(height: 5),
                  Text('Elige cómo ejecutar',
                      style: TextStyle(
                          fontSize: 22 * tokens.fs,
                          fontWeight: FontWeight.w700,
                          height: 1.12)),
                  const SizedBox(height: 8),
                  Text('Podrás cambiarlo luego en Ajustes → Núcleo.',
                      style: TextStyle(
                          color: BkTokens.muted,
                          fontSize: 12 * tokens.fs,
                          height: 1.5)),
                  const SizedBox(height: 13),
                  for (final option in ['proot', 'chroot']) ...[
                    BkEngineCard(
                        name: option,
                        selected: engine == option,
                        onTap: () =>
                            ref.read(engineProvider.notifier).update(option)),
                    const SizedBox(height: 12),
                  ],
                  if (engine == 'chroot') ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: BkTokens.surface,
                        border: Border.all(
                            color: BkTokens.warn.withValues(alpha: .45)),
                        borderRadius: BorderRadius.circular(BkTokens.radius),
                      ),
                      child: Text(
                          'chroot necesita root verificado. Se comprobará con su antes de instalar.',
                          style: TextStyle(
                              color: BkTokens.warn, fontSize: 11 * tokens.fs)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Spacer(),
                  BkPrimaryButton(
                      label: 'Continuar con $engine',
                      onPressed: () => context.go('/instalar')),
                ]),
          ),
        ),
      );
    });
  }
}
