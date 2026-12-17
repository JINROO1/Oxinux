import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oxinux/main.dart';

void main() {
  testWidgets('bienvenida permite recorrer tres páginas', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OxinuxApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('bksh — demo'), findsOneWidget);
    expect(find.text('Linux real,\nen tu bolsillo.'), findsOneWidget);
    await tester.drag(
        find.text('Linux real,\nen tu bolsillo.'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Elige tu motor.'), findsOneWidget);
    await tester.drag(find.text('Elige tu motor.'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Hermosa y tuya.'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
  });
}
