import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/bk_theme.dart';

final tokensProvider = StateProvider<BkTokens>((ref) => const BkTokens());
final engineProvider = StateProvider<String>((ref) => 'proot');
