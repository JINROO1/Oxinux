import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/screens/screens.dart';
import 'package:oxinux/state/app_state.dart';
import 'package:oxinux/theme/bk_theme.dart';

void main() {
  for (final route in ['instalar', 'terminal', 'distros', 'ajustes']) {
    testWidgets('motor sincronizado en $route', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildBkTheme(const BkTokens()),
          home: BkScreen(route),
        ),
      ));
      expect(find.text('proot · sin root'), findsOneWidget);
      container.read(engineProvider.notifier).update('chroot');
      await tester.pump();
      expect(find.text('chroot · requiere root'), findsOneWidget);
      expect(find.text('proot · sin root'), findsNothing);
      if (route == 'instalar') {
        expect(find.text('Descargar rootfs'), findsOneWidget);
        expect(find.text('en espera'), findsNWidgets(4));
        expect(find.byType(LinearProgressIndicator), findsNothing);
      }
    });
  }
}
