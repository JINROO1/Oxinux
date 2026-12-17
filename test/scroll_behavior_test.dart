import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxinux/theme/bk_scroll_behavior.dart';
import 'package:oxinux/theme/bk_theme.dart';

void main() {
  testWidgets('scroll usa barra de cuatro puntos con acento del tema',
      (tester) async {
    final theme = buildBkTheme(const BkTokens());
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      scrollBehavior: const BkScrollBehavior(),
      home: Scaffold(
        body: ListView.builder(
          itemCount: 40,
          itemBuilder: (context, index) => ListTile(title: Text('Fila $index')),
        ),
      ),
    ));
    expect(find.byType(Scrollbar), findsOneWidget);
    expect(tester.widget<Scrollbar>(find.byType(Scrollbar)).thickness, 4);
    expect(theme.scrollbarTheme.thumbColor!.resolve({}),
        BkSeed.fosforo.accent.withValues(alpha: .35));
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
