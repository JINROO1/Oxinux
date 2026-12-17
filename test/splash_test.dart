import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oxinux/main.dart';

void main() {
  testWidgets('arranque muestra estados honestos con texto ampliado',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
        child: OxinuxApp(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('BROWKNOW'), findsOneWidget);
    expect(find.text('No disponible'), findsNWidgets(2));
    expect(find.text('Sin comprobar'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
