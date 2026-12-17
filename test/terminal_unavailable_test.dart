import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/screens/screens.dart';
import 'package:oxinux/theme/bk_theme.dart';

void main() {
  testWidgets('sin PTY no se simula una sesión ni se habilitan teclas',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            theme: buildBkTheme(const BkTokens()),
            home: const BkScreen('terminal'))));
    expect(find.text('No hay sesión activa'), findsOneWidget);
    expect(find.text('0.4 ms'), findsNothing);
    expect(
        tester
            .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'ESC'))
            .onPressed,
        isNull);
    await tester.tap(find.byTooltip('Ocultar teclas'));
    await tester.pumpAndSettle();
    expect(find.text('Mostrar teclas extra'), findsOneWidget);
    expect(find.text('ESC'), findsNothing);
    await tester.tap(find.text('Mostrar teclas extra'));
    await tester.pumpAndSettle();
    expect(find.text('ESC'), findsOneWidget);
  });
}
