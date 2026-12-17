import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/bk_theme.dart';

// The production entry point injects initialized preferences. Tests can inject
// their own instance without accessing platform storage.
final preferencesProvider = Provider<SharedPreferences?>((ref) => null);
final initialPersistenceErrorProvider = Provider<String?>((ref) => null);
final persistenceErrorProvider = StateProvider<String?>(
  (ref) => ref.watch(initialPersistenceErrorProvider),
);

class PreferencesStore {
  PreferencesStore(this.preferences, this.onError);
  final SharedPreferences? preferences;
  final void Function(String) onError;
  Future<void> _pending = Future.value();

  void write(String key, Object value) {
    final prefs = preferences;
    if (prefs == null) return;
    _pending = _pending.then((_) async {
      try {
        final bool success;
        if (value is String) {
          success = await prefs.setString(key, value);
        } else if (value is double) {
          success = await prefs.setDouble(key, value);
        } else {
          throw ArgumentError('Tipo de preferencia no admitido');
        }
        if (!success)
          throw StateError('El almacenamiento rechazó la escritura');
      } catch (_) {
        onError(
            'No se pudieron guardar los ajustes. Revisa el almacenamiento.');
      }
    });
  }

  Future<void> flush() => _pending;
}

final preferencesStoreProvider = Provider<PreferencesStore>((ref) {
  var alive = true;
  ref.onDispose(() => alive = false);
  return PreferencesStore(ref.watch(preferencesProvider), (message) {
    if (alive) ref.read(persistenceErrorProvider.notifier).state = message;
  });
});

class TokensController extends StateNotifier<BkTokens> {
  TokensController(this._store) : super(_load(_store.preferences));
  final PreferencesStore _store;

  static BkTokens _load(SharedPreferences? preferences) {
    final name = preferences?.getString('appearance.seed.v1');
    final seed = BkSeed.all.where((value) => value.name == name).firstOrNull ??
        BkSeed.fosforo;
    final savedSize = preferences?.getDouble('appearance.fs.v1');
    final fs = savedSize != null && savedSize.isFinite
        ? savedSize.clamp(12 / 13, 17 / 13).toDouble()
        : 1.0;
    return BkTokens(seed: seed, fs: fs);
  }

  void update(BkTokens tokens) {
    state = tokens;
    _store.write('appearance.seed.v1', tokens.seed.name);
    _store.write('appearance.fs.v1', tokens.fs);
  }
}

class EngineController extends StateNotifier<String> {
  EngineController(this._store) : super(_load(_store.preferences));
  final PreferencesStore _store;

  static String _load(SharedPreferences? preferences) =>
      preferences?.getString('engine.v1') == 'chroot' ? 'chroot' : 'proot';

  void update(String value) {
    if (value != 'proot' && value != 'chroot') {
      throw ArgumentError.value(value, 'value', 'Motor desconocido');
    }
    state = value;
    _store.write('engine.v1', value);
  }
}

final tokensProvider = StateNotifierProvider<TokensController, BkTokens>(
  (ref) => TokensController(ref.watch(preferencesStoreProvider)),
);
final engineProvider = StateNotifierProvider<EngineController, String>(
  (ref) => EngineController(ref.watch(preferencesStoreProvider)),
);
