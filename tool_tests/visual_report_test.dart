import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/screens/screens.dart';
import 'package:oxinux/state/app_state.dart';
import 'package:oxinux/theme/bk_theme.dart';
import 'package:oxinux/theme/bk_scroll_behavior.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final uiFont = FontLoader('SpaceGrotesk')
      ..addFont(rootBundle.load('assets/fonts/SpaceGrotesk.ttf'));
    final monoFont = FontLoader('JetBrainsMono')
      ..addFont(rootBundle.load('assets/fonts/JetBrainsMono.ttf'));
    final iconFont = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([uiFont.load(), monoFont.load(), iconFont.load()]);
  });

  testWidgets('captura pantallas para informe visual', (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const routes = [
      'splash',
      'onboarding',
      'motor',
      'instalar',
      'terminal',
      'apariencia',
      'distros',
      'ajustes',
    ];
    const names = ['fosforo', 'ambar', 'plasma', 'hielo'];
    final output = Directory('visual-report/flutter')
      ..createSync(recursive: true);

    for (var theme = 0; theme < BkSeed.all.length; theme++) {
      for (final scale in [1.0, 1.25]) {
        final tokens = BkTokens(seed: BkSeed.all[theme], fs: scale);
        for (var screen = 0; screen < routes.length; screen++) {
          // Each capture starts with fresh navigation, scroll and provider state.
          final container = ProviderContainer();
          container.read(tokensProvider.notifier).update(tokens);
          final boundaryKey = GlobalKey();
          await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: boundaryKey,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                scrollBehavior: const BkScrollBehavior(),
                theme: buildBkTheme(tokens),
                home: BkScreen(routes[screen]),
              ),
            ),
          ));
          await tester.pumpAndSettle();
          final boundary = boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final bytes = await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 1);
            try {
              final data =
                  await image.toByteData(format: ui.ImageByteFormat.png);
              if (data == null) {
                throw StateError('No se pudo codificar la captura');
              }
              return data.buffer.asUint8List();
            } finally {
              image.dispose();
            }
          });
          if (bytes == null) {
            throw StateError('No se pudo generar la captura');
          }
          final id = (screen + 1).toString().padLeft(2, '0');
          final file = 's$id-${names[theme]}-${scale.toStringAsFixed(2)}.png';
          File('${output.path}/$file').writeAsBytesSync(bytes);
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
