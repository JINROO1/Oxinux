import 'package:flutter/material.dart';

import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

/// Disabled installation state, without invented progress or distribution metadata.
class BkInstall extends StatelessWidget {
  const BkInstall({super.key, required this.engine});
  final String engine;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BkTokens.surface,
          border: Border.all(color: BkTokens.border),
          borderRadius: BorderRadius.circular(BkTokens.radius),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('BrowKnow Linux',
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15 * tokens.fs)),
          const SizedBox(height: 8),
          BkEngineBadge(engine: engine),
        ]),
      ),
      const SizedBox(height: 18),
      Text('MIRROR DE DESCARGA',
          style: TextStyle(
              color: BkTokens.muted,
              fontFamily: 'JetBrainsMono',
              fontSize: 10 * tokens.fs)),
      const SizedBox(height: 8),
      const Text('No disponible hasta configurar el manifiesto verificado.',
          style: TextStyle(color: BkTokens.muted)),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BkTokens.surface,
          border: Border.all(color: BkTokens.border),
          borderRadius: BorderRadius.circular(BkTokens.radius),
        ),
        child: Column(children: [
          for (final step in const [
            'Descargar rootfs',
            'Verificar SHA-256',
            'Extraer rootfs',
            'Configurar usuario y montajes',
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                const Icon(Icons.circle_outlined,
                    color: BkTokens.muted, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(step)),
                const SizedBox(width: 8),
                Text('en espera',
                    style: TextStyle(
                        color: BkTokens.muted,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10 * tokens.fs)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 18),
      const Text(
          'La instalación aún no está disponible: faltan el núcleo Rust y el manifiesto verificado.',
          style: TextStyle(color: BkTokens.muted)),
      if (engine == 'chroot') ...[
        const SizedBox(height: 12),
        const Text('Se necesita root verificado antes de instalar con chroot.',
            style: TextStyle(color: BkTokens.warn)),
      ],
    ]);
  }
}
