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
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                    child: Text(label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: seed.ink,
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 14 * tokens.fs,
                        ))),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 16, color: seed.ink),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class BkEngineCard extends StatelessWidget {
  const BkEngineCard(
      {super.key,
      required this.name,
      required this.selected,
      required this.onTap});
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    final isRoot = name == 'chroot';
    final accent = tokens.seed.accent;
    final stateColor = isRoot ? BkTokens.warn : BkTokens.ok;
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [BkTokens.surface, BkTokens.surfaceLow]),
              borderRadius: BorderRadius.circular(BkTokens.radius),
              border:
                  Border.all(color: selected ? accent : BkTokens.borderSubtle),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: accent.withValues(alpha: .14), blurRadius: 24)
                    ]
                  : [],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: BkTokens.surfaceLow,
                      border: Border.all(color: BkTokens.border),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(
                      isRoot ? Icons.bolt_outlined : Icons.shield_outlined,
                      color: BkTokens.muted,
                      size: 18),
                ),
                const SizedBox(width: 11),
                Expanded(
                    child: Text(name,
                        style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 13 * tokens.fs,
                            fontWeight: FontWeight.w700))),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                      color: stateColor.withValues(alpha: .08),
                      border:
                          Border.all(color: stateColor.withValues(alpha: .45)),
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(isRoot ? 'REQUIERE ROOT' : 'SIN ROOT',
                      style: TextStyle(
                          color: stateColor,
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9 * tokens.fs,
                          letterSpacing: .7)),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? accent : BkTokens.surfaceLow,
                      border: Border.all(
                          color: selected ? accent : BkTokens.border)),
                  child: Icon(Icons.check,
                      size: 13,
                      color: selected ? tokens.seed.ink : BkTokens.muted),
                ),
              ]),
              const SizedBox(height: 9),
              Text(
                  isRoot
                      ? 'Rendimiento nativo y acceso directo al kernel. Para dispositivos rooteados.'
                      : 'Espacio de usuario. Funciona en cualquier Android, sin modificar el sistema.',
                  style: TextStyle(
                      color: BkTokens.muted,
                      fontSize: 12 * tokens.fs,
                      height: 1.5)),
              const SizedBox(height: 9),
              _Spec(
                  label: 'Velocidad',
                  value: isRoot ? '★★★★' : '★★★☆',
                  color: accent),
              _Spec(
                  label: 'Aislamiento',
                  value: isRoot ? 'Medio' : 'Alto',
                  color: stateColor),
              _Spec(label: 'Requisitos', value: isRoot ? 'Root' : 'Ninguno'),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    final isStars = label == 'Velocidad';
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(
                color: BkTokens.muted,
                fontFamily: 'JetBrainsMono',
                fontSize: 10 * tokens.fs)),
        if (isStars)
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (final star in value.runes)
              Icon(star == '★'.runes.first ? Icons.star : Icons.star_border,
                  color: color, size: 10 * tokens.fs),
          ])
        else
          Text(value,
              style: TextStyle(
                  color: color ?? BkTokens.text,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10 * tokens.fs)),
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
