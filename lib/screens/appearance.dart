import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';

class BkAppearance extends ConsumerWidget {
  const BkAppearance({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = ref.watch(tokensProvider);
    void update(BkTokens value) =>
        ref.read(tokensProvider.notifier).state = value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.32,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final seed in BkSeed.all)
              _ThemeCard(
                seed: seed,
                selected: seed.name == tokens.seed.name,
                onTap: () => update(tokens.copyWith(seed: seed)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Tamaño de fuente'),
            Text('${(tokens.fs * 13).toStringAsFixed(1)} px',
                style: TextStyle(color: tokens.seed.accent)),
          ],
        ),
        Slider(
          value: tokens.fs * 13,
          min: 12,
          max: 17,
          onChanged: (value) => update(tokens.copyWith(fs: value / 13)),
        ),
        const SizedBox(height: 8),
        Text(
          'El interlineado, la opacidad, el cursor y los efectos de terminal estarán disponibles al integrar el núcleo.',
          style: TextStyle(color: BkTokens.muted, fontSize: 12 * tokens.fs),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => update(const BkTokens()),
          child: const Text('Restablecer apariencia'),
        ),
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.seed,
    required this.selected,
    required this.onTap,
  });

  final BkSeed seed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema ${seed.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BkTokens.radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: seed.terminal,
              borderRadius: BorderRadius.circular(BkTokens.radius),
              border:
                  Border.all(color: selected ? seed.accent : BkTokens.border),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: seed.accent.withValues(alpha: .14),
                          blurRadius: 16)
                    ]
                  : [],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(seed.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: seed.accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13 * tokens.fs)),
                  ),
                  if (selected)
                    Icon(Icons.check_circle, color: seed.accent, size: 18),
                ]),
                Text('dev@browknow:~\$',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: seed.accent,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 9 * tokens.fs)),
                Row(children: [
                  _Dot(seed.accent),
                  const SizedBox(width: 5),
                  _Dot(seed.secondary),
                  const SizedBox(width: 5),
                  _Dot(seed.ink),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
