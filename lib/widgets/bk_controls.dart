import 'package:flutter/material.dart';

import '../theme/bk_theme.dart';

class BkPrimaryButton extends StatelessWidget {
  const BkPrimaryButton(
      {super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    final seed = tokens.seed;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [seed.accent, seed.secondary]),
        borderRadius: BorderRadius.circular(BkTokens.radius * .7),
        boxShadow: [
          BoxShadow(
            color: seed.accent.withValues(alpha: .35),
            blurRadius: 22,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(BkTokens.radius * .7),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: seed.ink,
                  fontFamily: 'JetBrainsMono',
                  fontWeight: FontWeight.w700,
                  fontSize: 12 * tokens.fs,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BkEngineCard extends StatelessWidget {
  const BkEngineCard({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    final isRoot = name == 'chroot';
    final accent = tokens.seed.accent;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BkTokens.radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: BkTokens.surface,
              borderRadius: BorderRadius.circular(BkTokens.radius),
              border: Border.all(color: selected ? accent : BkTokens.border),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: accent.withValues(alpha: .14), blurRadius: 18)
                    ]
                  : [],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(isRoot ? Icons.bolt : Icons.shield_outlined,
                      color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(name,
                        style: const TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontWeight: FontWeight.w700)),
                  ),
                  Text(isRoot ? 'REQUIERE ROOT' : 'SIN ROOT',
                      style: TextStyle(
                        color: isRoot ? BkTokens.warn : BkTokens.ok,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10 * tokens.fs,
                      )),
                  const SizedBox(width: 8),
                  Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                      color: selected ? accent : BkTokens.muted, size: 20),
                ]),
                const SizedBox(height: 10),
                Text(
                  isRoot
                      ? 'Rendimiento nativo y acceso directo al kernel. Para dispositivos rooteados.'
                      : 'Espacio de usuario. Funciona sin modificar el sistema.',
                  style: TextStyle(
                      color: BkTokens.muted, fontSize: 13 * tokens.fs),
                ),
                const SizedBox(height: 10),
                _Spec(label: 'Velocidad', value: isRoot ? '★★★★' : '★★★☆'),
                _Spec(label: 'Aislamiento', value: isRoot ? 'Medio' : 'Alto'),
                _Spec(label: 'Requisitos', value: isRoot ? 'Root' : 'Ninguno'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(
                color: BkTokens.muted,
                fontFamily: 'JetBrainsMono',
                fontSize: 10 * tokens.fs)),
        Text(value,
            style: TextStyle(
                fontFamily: 'JetBrainsMono', fontSize: 10 * tokens.fs)),
      ]),
    );
  }
}

class BkEngineBadge extends StatelessWidget {
  const BkEngineBadge({super.key, required this.engine});
  final String engine;

  @override
  Widget build(BuildContext context) {
    final isRoot = engine == 'chroot';
    final color = isRoot ? BkTokens.warn : BkTokens.ok;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        border: Border.all(color: color.withValues(alpha: .45)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(isRoot ? 'chroot · requiere root' : 'proot · sin root',
          style: TextStyle(
              color: color, fontFamily: 'JetBrainsMono', fontSize: 10)),
    );
  }
}
