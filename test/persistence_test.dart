import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oxinux/state/app_state.dart';
import 'package:oxinux/theme/bk_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('motor y apariencia sobreviven a un nuevo contenedor', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    first.read(engineProvider.notifier).update('chroot');
    first.read(tokensProvider.notifier).update(
          const BkTokens(seed: BkSeed.all[2], fs: 1.2),
        );
    await first.read(preferencesStoreProvider).flush();
    first.dispose();

    final restored = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(restored.dispose);
    expect(restored.read(engineProvider), 'chroot');
    expect(restored.read(tokensProvider).seed.name, 'Plasma');
    expect(restored.read(tokensProvider).fs, 1.2);
  });

  test('valores no válidos usan valores seguros', () async {
    SharedPreferences.setMockInitialValues({
      'engine.v1': 'otro',
      'appearance.seed.v1': 'desconocido',
      'appearance.fs.v1': 10.0,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    expect(container.read(engineProvider), 'proot');
    expect(container.read(tokensProvider).seed, BkSeed.fosforo);
    expect(container.read(tokensProvider).fs, 17 / 13);
  });
}
