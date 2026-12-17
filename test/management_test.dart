import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/screens/screens.dart';
import 'package:oxinux/theme/bk_theme.dart';

void main() {
  testWidgets('distros no inventa almacenamiento ni lista instalada',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            theme: buildBkTheme(const BkTokens()),
            home: const BkScreen('distros'))));
    expect(find.text('Datos no disponibles'), findsOneWidget);
    expect(find.text('Distros no disponibles'), findsOneWidget);
    expect(find.text('Instalar nueva distro'), findsOneWidget);
    expect(find.text('1.2 GB'), findsNothing);
  });

  testWidgets('ajustes no presenta métricas ni borrado falso', (tester) async {
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            theme: buildBkTheme(const BkTokens()),
            home: const BkScreen('ajustes'))));
    expect(find.text('NÚCLEO NO DISPONIBLE'), findsOneWidget);
    expect(find.text('0.4ms'), findsNothing);
    await tester.ensureVisible(find.text('Eliminar rootfs de BrowKnow'));
    final button = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Eliminar rootfs de BrowKnow'));
    expect(button.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
