import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oxinux/main.dart';

void main() {
  testWidgets('navega desde el inicio a la elección de motor', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OxinuxApp()));
    await tester.pumpAndSettle();
    expect(find.text('BROWKNOW'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(find.text('Elige cómo ejecutar'), findsOneWidget);
    expect(find.text('Continuar con proot'), findsOneWidget);
    await tester.tap(find.text('chroot'));
    await tester.pumpAndSettle();
    expect(find.text('Continuar con chroot'), findsOneWidget);
  });
}
