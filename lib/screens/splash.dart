import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

/// Until the bridge exists, display its actual availability instead of fake checks.
class BkSplash extends StatelessWidget {
  const BkSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    final seed = tokens.seed;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - 48).clamp(0, double.infinity)),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [seed.accent, seed.secondary]),
                        borderRadius:
                            BorderRadius.circular(BkTokens.radius * .65),
                        boxShadow: [
                          BoxShadow(
                              color: seed.accent.withValues(alpha: .35),
                              blurRadius: 22)
                        ],
                      ),
                      child: Center(
                        child: Text('>_',
                            style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontWeight: FontWeight.w700,
                                fontSize: 30 * tokens.fs,
                                color: seed.ink)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('BROWKNOW',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: seed.accent,
                          fontFamily: 'JetBrainsMono',
                          fontWeight: FontWeight.w700,
                          fontSize: 21 * tokens.fs,
                          letterSpacing: 5,
                          shadows: [
                            Shadow(
                                color: seed.accent.withValues(alpha: .55),
                                blurRadius: 7)
                          ],
                        )),
                    const SizedBox(height: 6),
                    Text('TERMINAL LINUX · RUST CORE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: BkTokens.muted,
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5 * tokens.fs,
                          letterSpacing: 1.2,
                        )),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: BkTokens.surface,
                        border: Border.all(color: BkTokens.border),
                        borderRadius: BorderRadius.circular(BkTokens.radius),
                      ),
                      child: const Column(children: [
                        _BootRow(label: 'bk-core', status: 'No disponible'),
                        Divider(color: BkTokens.border),
                        _BootRow(label: 'bridge FFI', status: 'No disponible'),
                        Divider(color: BkTokens.border),
                        _BootRow(label: 'rootfs', status: 'Sin comprobar'),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'El núcleo Rust y el bridge aún no están disponibles.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: BkTokens.muted),
                    ),
                    const SizedBox(height: 16),
                    BkPrimaryButton(
                        label: 'Continuar',
                        onPressed: () => context.go('/onboarding')),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BootRow extends StatelessWidget {
  const _BootRow({required this.label, required this.status});
  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Semantics(
      label: '$label: $status',
      child: ExcludeSemantics(
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontFamily: 'JetBrainsMono', fontSize: 11 * tokens.fs))),
          Flexible(
              child: Text(status,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      color: BkTokens.warn,
                      fontFamily: 'JetBrainsMono',
                      fontSize: 10 * tokens.fs))),
        ]),
      ),
    );
  }
}
