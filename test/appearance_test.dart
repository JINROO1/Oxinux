import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/screens/appearance.dart';
import 'package:oxinux/state/app_state.dart';
import 'package:oxinux/theme/bk_theme.dart';

void main() {
  test('el tema admite escala de fuente ampliada', () {
    expect(() => buildBkTheme(const BkTokens(fs: 1.25)), returnsNormally);
  });

  testWidgets('selección de tema y restablecimiento actualizan el estado',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildBkTheme(const BkTokens()),
        home:
            const Scaffold(body: SingleChildScrollView(child: BkAppearance())),
      ),
    ));
    expect(find.text('Fósforo'), findsOneWidget);
    expect(find.text('Hielo'), findsOneWidget);
    await tester.tap(find.text('Plasma'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).seed.name, 'Plasma');
    container
        .read(tokensProvider.notifier)
        .update(container.read(tokensProvider).copyWith(fs: 1.2));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Restablecer apariencia'));
    await tester.tap(find.text('Restablecer apariencia'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).seed.name, 'Fósforo');
    expect(container.read(tokensProvider).fs, 1);
  });

  testWidgets('controles actualizan cursor y scanlines', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildBkTheme(const BkTokens()),
        home:
            const Scaffold(body: SingleChildScrollView(child: BkAppearance())),
      ),
    ));
    await tester.ensureVisible(find.text('Línea'));
    await tester.tap(find.text('Línea'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).cursor, BkCursor.line);
    await tester.ensureVisible(find.text('Scanlines CRT'));
    await tester.tap(find.text('Scanlines CRT'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).scan, isFalse);
    await tester.ensureVisible(find.text('Restablecer apariencia'));
    await tester.tap(find.text('Restablecer apariencia'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).cursor, BkCursor.block);
    expect(container.read(tokensProvider).scan, isTrue);
  });
}
