import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await precacheLumenGlass();
  runApp(const LumenGlassExampleApp());
}

class LumenGlassExampleApp extends StatelessWidget {
  const LumenGlassExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LumenApp(
      theme: LumenThemeData.dark(
        surfaceRenderer: const LumenGlassRenderer(),
      ),
      home: const LumenGlassShowcase(),
    );
  }
}

class LumenGlassShowcase extends StatelessWidget {
  const LumenGlassShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF10152D),
            Color(0xFF253F68),
            Color(0xFF6A477A),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Lumen Glass',
                style: LumenTheme.of(context).typography.display.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Adaptive materials for functional interface chrome.',
                style: LumenTheme.of(context).typography.body.copyWith(
                      color: const Color(0xFFDCE5FA),
                    ),
              ),
              const SizedBox(height: 24),
              LumenGlassLayer(
                settings: const LumenGlassSettings(),
                useBackdropGroup: true,
                child: LumenNavigationMenu(
                  material: LumenGlassMaterial.regular.toDefinition(),
                  items: const [
                    LumenNavigationMenuItem(
                      label: Text('Discover'),
                      selected: true,
                    ),
                    LumenNavigationMenuItem(label: Text('Library')),
                    LumenNavigationMenuItem(label: Text('Search')),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Regular',
                style: LumenTheme.of(context).typography.title.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Adaptive glass for navigation and controls.',
                style: LumenTheme.of(context).typography.body.copyWith(
                      color: const Color(0xFFDCE5FA),
                    ),
              ),
              const SizedBox(height: 16),
              LumenGlassLayer(
                settings: const LumenGlassSettings(
                  variant: LumenGlassVariant.regular,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LumenButton(
                    onPressed: () {},
                    material: LumenGlassMaterial.tinted.toDefinition(),
                    child: const Text('Primary action'),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Clear over media',
                style: LumenTheme.of(context).typography.title.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Use Clear selectively, with a deliberate dimming layer and '
                'strong foreground contrast.',
                style: LumenTheme.of(context).typography.body.copyWith(
                      color: const Color(0xFFDCE5FA),
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFE3A36E),
                            Color(0xFFAB618C),
                            Color(0xFF304E88),
                          ],
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        color: const Color(0x55000000),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: LumenGlassLayer(
                          settings: const LumenGlassSettings(
                            variant: LumenGlassVariant.clear,
                          ),
                          child: LumenButton(
                            onPressed: () {},
                            material: LumenGlassMaterial.clear.toDefinition(
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text('Open media'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Performance',
                style: LumenTheme.of(context).typography.title.copyWith(
                      color: const Color(0xFFFFFFFF),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Keep sibling controls in a shared layer. Avoid overlapping '
                'captures and unnecessary glass-on-glass effects.',
                style: LumenTheme.of(context).typography.body.copyWith(
                      color: const Color(0xFFDCE5FA),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
