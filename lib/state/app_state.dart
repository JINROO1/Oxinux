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
        } else if (value is bool) {
          success = await prefs.setBool(key, value);
        } else {
          throw ArgumentError('Tipo de preferencia no admitido');
        }
        if (!success) {
          throw StateError('El almacenamiento rechazó la escritura');
        }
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
    final name = preferences?.get('appearance.seed.v1');
    final seed = BkSeed.all.where((value) => value.name == name).firstOrNull ??
        BkSeed.fosforo;
    double number(String key, double fallback, double min, double max) {
      final value = preferences?.get(key);
      return value is double && value.isFinite
          ? value.clamp(min, max).toDouble()
          : fallback;
    }

    bool boolean(String key, bool fallback) {
      final value = preferences?.get(key);
      return value is bool ? value : fallback;
    }

    final cursorName = preferences?.get('appearance.cursor.v1');
    final cursor = BkCursor.values
            .where((value) => value.name == cursorName)
            .firstOrNull ??
        BkCursor.block;
    return BkTokens(
      seed: seed,
      fs: number('appearance.fs.v1', 1, 12 / 13, 17 / 13),
      lh: number('appearance.lh.v1', 1.4, 1.2, 1.6),
      op: number('appearance.op.v1', .94, .6, 1),
      cursor: cursor,
      scan: boolean('appearance.scan.v1', true),
      ligatures: boolean('appearance.ligatures.v1', true),
      haptics: boolean('appearance.haptics.v1', false),
    );
  }

  void update(BkTokens tokens) {
    final old = state;
    state = tokens;
    if (old.seed.name != tokens.seed.name) {
      _store.write('appearance.seed.v1', tokens.seed.name);
    }
    if (old.fs != tokens.fs) {
      _store.write('appearance.fs.v1', tokens.fs);
    }
    if (old.lh != tokens.lh) {
      _store.write('appearance.lh.v1', tokens.lh);
    }
    if (old.op != tokens.op) {
      _store.write('appearance.op.v1', tokens.op);
    }
    if (old.cursor != tokens.cursor) {
      _store.write('appearance.cursor.v1', tokens.cursor.name);
    }
    if (old.scan != tokens.scan) {
      _store.write('appearance.scan.v1', tokens.scan);
    }
    if (old.ligatures != tokens.ligatures) {
      _store.write('appearance.ligatures.v1', tokens.ligatures);
    }
    if (old.haptics != tokens.haptics) {
      _store.write('appearance.haptics.v1', tokens.haptics);
    }
  }
}

class EngineController extends StateNotifier<String> {
  EngineController(this._store) : super(_load(_store.preferences));
  final PreferencesStore _store;

  static String _load(SharedPreferences? preferences) =>
      preferences?.get('engine.v1') == 'chroot' ? 'chroot' : 'proot';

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
