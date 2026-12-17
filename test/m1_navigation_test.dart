import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/main.dart';
import 'package:oxinux/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('flujo M1 y retroceso conservan tema y motor', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    router.go('/splash');
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const OxinuxApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('chroot'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continuar con chroot'));
    await tester.tap(find.text('Continuar con chroot'));
    await tester.pumpAndSettle();
    expect(find.text('Descargar rootfs'), findsOneWidget);
    expect(find.text('chroot · requiere root'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Elige cómo ejecutar'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya tengo una distro'));
    await tester.pumpAndSettle();
    expect(find.text('Tus sistemas'), findsOneWidget);
    await tester.tap(find.text('Terminal'));
    await tester.pumpAndSettle();
    expect(find.text('No hay sesión activa'), findsOneWidget);
    expect(find.text('chroot · requiere root'), findsOneWidget);
    await tester.tap(find.text('Temas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plasma'));
    await tester.pumpAndSettle();
    expect(container.read(tokensProvider).seed.name, 'Plasma');
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('chroot · requiere root'), findsOneWidget);
    await container.read(preferencesStoreProvider).flush();
    expect(prefs.getString('engine.v1'), 'chroot');
    expect(prefs.getString('appearance.seed.v1'), 'Plasma');
  });
}
