import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

/// Layout for the absence of a PTY; controls cannot send simulated input.
class BkTerminalUnavailable extends StatefulWidget {
  const BkTerminalUnavailable({super.key, required this.engine});
  final String engine;

  @override
  State<BkTerminalUnavailable> createState() => _BkTerminalUnavailableState();
}

class _BkTerminalUnavailableState extends State<BkTerminalUnavailable> {
  bool _showKeys = true;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: BkTokens.border)),
        ),
        child: Row(children: [
          Text('Sin sesión',
              style: TextStyle(
                  color: BkTokens.muted,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 12 * tokens.fs)),
          const Spacer(),
          const IconButton(
              onPressed: null,
              tooltip: 'Nueva sesión no disponible',
              icon: Icon(Icons.add)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Align(
            alignment: Alignment.centerLeft,
            child: BkEngineBadge(engine: widget.engine)),
      ),
      Expanded(
        child: Container(
          color: BkTokens.background,
          child: Stack(children: [
            Container(color: tokens.seed.terminal.withValues(alpha: tokens.op)),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: SelectionArea(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.terminal, size: 38, color: tokens.seed.accent),
                  const SizedBox(height: 16),
                  Text('No hay sesión activa',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                      'La terminal BrowKnow aún no está disponible: falta instalar la distro.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: BkTokens.muted, height: tokens.lh)),
                  const SizedBox(height: 16),
                  if (!kIsWeb &&
                      defaultTargetPlatform == TargetPlatform.android) ...[
                    OutlinedButton(
                        onPressed: () => context.push('/shell-local'),
                        child: const Text('Abrir shell local de Android')),
                    const SizedBox(height: 8),
                    const Text('No es BrowKnow ni utiliza proot o chroot.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: BkTokens.muted)),
                  ],
                  OutlinedButton(
                      onPressed: () => context.go('/motor'),
                      child: const Text('Instalar una distro')),
                ])),
              ),
            ),
            if (tokens.scan)
              const Positioned.fill(
                  child: IgnorePointer(
                      child: RepaintBoundary(
                child: CustomPaint(painter: _Scanlines()),
              ))),
          ]),
        ),
      ),
      if (_showKeys)
        Row(children: [
          Expanded(
              child: SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    children: [
                      for (final key in const [
                        'ESC',
                        '⇥',
                        'CTRL',
                        'ALT',
                        '⏎',
                        '←',
                        '↑',
                        '↓',
                        '→',
                        'Pegar'
                      ])
                        Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: OutlinedButton(
                              onPressed: null,
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8)),
                              child: Text(key),
                            )),
                    ],
                  ))),
          IconButton(
            tooltip: 'Ocultar teclas',
            onPressed: () => setState(() => _showKeys = false),
            icon: const Icon(Icons.keyboard_hide_outlined),
          ),
        ])
      else
        TextButton.icon(
          onPressed: () => setState(() => _showKeys = true),
          icon: const Icon(Icons.keyboard_outlined),
          label: const Text('Mostrar teclas extra'),
        ),
    ]);
  }
}

class _Scanlines extends CustomPainter {
  const _Scanlines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BkTokens.background.withValues(alpha: .16)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Scanlines oldDelegate) => false;
}
