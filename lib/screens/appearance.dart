import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../theme/bk_theme.dart';

class BkAppearance extends ConsumerWidget {
  const BkAppearance({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = ref.watch(tokensProvider);
    void update(BkTokens value) =>
        ref.read(tokensProvider.notifier).update(value);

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
        _AppearanceSlider(
          label: 'Interlineado',
          value: tokens.lh,
          valueLabel: '×${tokens.lh.toStringAsFixed(2)}',
          min: 1.2,
          max: 1.6,
          onChanged: (value) => update(tokens.copyWith(lh: value)),
        ),
        _AppearanceSlider(
          label: 'Opacidad del fondo',
          value: tokens.op,
          valueLabel: '${(tokens.op * 100).round()}%',
          min: .6,
          max: 1,
          onChanged: (value) => update(tokens.copyWith(op: value)),
        ),
        const SizedBox(height: 12),
        const Text('Cursor'),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<BkCursor>(
            segments: const [
              ButtonSegment(value: BkCursor.block, label: Text('Bloque')),
              ButtonSegment(value: BkCursor.bar, label: Text('Barra')),
              ButtonSegment(value: BkCursor.line, label: Text('Línea')),
            ],
            selected: {tokens.cursor},
            onSelectionChanged: (value) =>
                update(tokens.copyWith(cursor: value.first)),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Scanlines CRT'),
          value: tokens.scan,
          onChanged: (value) => update(tokens.copyWith(scan: value)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ligaduras de fuente'),
          value: tokens.ligatures,
          onChanged: (value) => update(tokens.copyWith(ligatures: value)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Vibración al teclear'),
          subtitle: const Text('Se aplicará al integrar la terminal'),
          value: tokens.haptics,
          onChanged: (value) => update(tokens.copyWith(haptics: value)),
        ),
        const SizedBox(height: 12),
        _TerminalPreview(tokens: tokens),
        const SizedBox(height: 16),
        const Text('Paleta activa · toca para copiar'),
        const SizedBox(height: 8),
        Wrap(children: [
          for (final color in [
            tokens.seed.accent,
            tokens.seed.secondary,
            BkTokens.magenta,
            BkTokens.warn,
            BkTokens.error,
            BkTokens.ok,
            BkTokens.info,
            BkTokens.text
          ])
            _PaletteColor(color: color),
        ]),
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

class _AppearanceSlider extends StatelessWidget {
  const _AppearanceSlider(
      {required this.label,
      required this.value,
      required this.valueLabel,
      required this.min,
      required this.max,
      required this.onChanged});
  final String label;
  final double value, min, max;
  final String valueLabel;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label),
          Text(valueLabel,
              style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        ]),
        Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            semanticFormatterCallback: (_) => '$label $valueLabel'),
      ]);
}

class _TerminalPreview extends StatelessWidget {
  const _TerminalPreview({required this.tokens});
  final BkTokens tokens;

  @override
  Widget build(BuildContext context) {
    final cursor = switch (tokens.cursor) {
      BkCursor.block => '▮',
      BkCursor.bar => '▏',
      BkCursor.line => '▁',
    };
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
          color: BkTokens.background,
          borderRadius: BorderRadius.circular(BkTokens.radius * .7)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(BkTokens.radius * .7),
        child: Stack(children: [
          Container(
            width: double.infinity,
            color: tokens.seed.terminal.withValues(alpha: tokens.op),
            padding: const EdgeInsets.all(12),
            child: Text('bksh — demo\ndev@browknow:~\$ $cursor',
                style: TextStyle(
                    color: tokens.seed.accent,
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11 * tokens.fs,
                    height: tokens.lh,
                    fontFeatures: [
                      tokens.ligatures
                          ? const FontFeature.enable('liga')
                          : const FontFeature.disable('liga')
                    ])),
          ),
          if (tokens.scan)
            Positioned.fill(
                child: IgnorePointer(
                    child: RepaintBoundary(
              child: CustomPaint(
                  painter: _ScanlinePainter(
                      color: BkTokens.background.withValues(alpha: .16))),
            ))),
        ]),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PaletteColor extends StatelessWidget {
  const _PaletteColor({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Flutter 3.27 does not expose Color.toARGB32.
    // ignore: deprecated_member_use
    final argb = color.value;
    final hex =
        '#${(argb & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return Semantics(
      button: true,
      label: 'Copiar $hex',
      child: InkWell(
        onTap: () async {
          try {
            await Clipboard.setData(ClipboardData(text: hex));
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('$hex copiado')));
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No se pudo copiar el color')));
            }
          }
        },
        child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
                child: Container(
              width: 30,
              height: 22,
              decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: BkTokens.border),
                  borderRadius: BorderRadius.circular(7)),
            ))),
      ),
    );
  }
}
