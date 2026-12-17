import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/bk_theme.dart';
import '../widgets/bk_controls.dart';

class BkOnboarding extends StatefulWidget {
  const BkOnboarding({super.key});

  @override
  State<BkOnboarding> createState() => _BkOnboardingState();
}

class _BkOnboardingState extends State<BkOnboarding> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (value) => setState(() => _index = value),
                children: const [
                  _WelcomePage(
                    title: 'Linux real,\nen tu bolsillo.',
                    description:
                        'Instala BrowKnow Linux y úsala como una terminal nativa.',
                    features: [
                      _Feature(Icons.memory, 'Núcleo Rust',
                          'PTY y sesiones en un núcleo nativo'),
                      _Feature(Icons.shield_outlined, 'proot o chroot',
                          'Sin root, o nativo si tu dispositivo lo tiene'),
                      _Feature(Icons.palette_outlined, 'Hermosa y tuya',
                          'Temas CRT para personalizar tu terminal'),
                    ],
                  ),
                  _WelcomePage(
                    title: 'Elige tu motor.',
                    description:
                        'Selecciona proot sin root o chroot para dispositivos con root verificado.',
                    features: [
                      _Feature(Icons.shield_outlined, 'proot',
                          'Espacio de usuario sin modificar el sistema'),
                      _Feature(Icons.bolt, 'chroot',
                          'Requiere root y confirmación explícita'),
                    ],
                  ),
                  _WelcomePage(
                    title: 'Hermosa y tuya.',
                    description:
                        'Elige uno de los cuatro temas y ajusta el tamaño de la fuente.',
                    features: [
                      _Feature(Icons.palette_outlined, 'Temas CRT',
                          'Fósforo, Ámbar CRT, Plasma y Hielo'),
                      _Feature(Icons.tune, 'Apariencia',
                          'Personaliza tu espacio de trabajo'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Semantics(
                    label: 'Página ${i + 1} de 3',
                    selected: _index == i,
                    button: true,
                    child: InkWell(
                      onTap: () => _pages.animateToPage(i,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: _index == i ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _index == i
                                ? tokens.seed.accent
                                : BkTokens.border,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            BkPrimaryButton(
                label: 'Comenzar', onPressed: () => context.go('/motor')),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => context.go('/distros'),
                child: const Text('Ya tengo una distro'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage(
      {required this.title, required this.description, required this.features});
  final String title;
  final String description;
  final List<_Feature> features;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return ListView(
      children: [
        const _DemoTerminal(),
        const SizedBox(height: 20),
        Text(title,
            style: TextStyle(
                fontSize: 25 * tokens.fs,
                fontWeight: FontWeight.w700,
                height: 1.12)),
        const SizedBox(height: 8),
        Text(description, style: const TextStyle(color: BkTokens.muted)),
        const SizedBox(height: 20),
        ...features,
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .08),
            border: Border.all(color: accent.withValues(alpha: .35)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(description, style: const TextStyle(color: BkTokens.muted)),
        ])),
      ]),
    );
  }
}

class _DemoTerminal extends StatelessWidget {
  const _DemoTerminal();

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Container(
      decoration: BoxDecoration(
        color: tokens.seed.terminal,
        border: Border.all(color: BkTokens.border),
        borderRadius: BorderRadius.circular(BkTokens.radius),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text('bksh — demo',
              style: TextStyle(
                  color: BkTokens.muted,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10 * tokens.fs)),
        ),
        const Divider(height: 1, color: BkTokens.border),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Text('dev@browknow:~\$ bk start\n\n dev@browknow:~\$ ▌',
              style: TextStyle(
                color: tokens.seed.accent,
                fontFamily: 'JetBrainsMono',
                fontSize: 10.5 * tokens.fs,
                shadows: [
                  Shadow(
                      color: tokens.seed.accent.withValues(alpha: .35),
                      blurRadius: 6)
                ],
              )),
        ),
      ]),
    );
  }
}
