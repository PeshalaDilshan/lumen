import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

const _homeIcon = IconData(0xe88a, fontFamily: 'MaterialIcons');
const _appsIcon = IconData(0xe5c3, fontFamily: 'MaterialIcons');
const _radioIcon = IconData(0xe03e, fontFamily: 'MaterialIcons');
const _libraryIcon = IconData(0xe030, fontFamily: 'MaterialIcons');
const _searchIcon = IconData(0xe8b6, fontFamily: 'MaterialIcons');
const _backIcon = IconData(0xe5c4, fontFamily: 'MaterialIcons');
const _visibilityIcon = IconData(0xe8f4, fontFamily: 'MaterialIcons');
const _shareIcon = IconData(0xe80d, fontFamily: 'MaterialIcons');
const _moreIcon = IconData(0xe5d3, fontFamily: 'MaterialIcons');
const _tuneIcon = IconData(0xe8b8, fontFamily: 'MaterialIcons');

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

class LumenGlassShowcase extends StatefulWidget {
  const LumenGlassShowcase({super.key});

  @override
  State<LumenGlassShowcase> createState() => _LumenGlassShowcaseState();
}

class _LumenGlassShowcaseState extends State<LumenGlassShowcase> {
  int _selectedDestination = 0;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF071321),
            Color(0xFF183B5B),
            Color(0xFF754B79),
            Color(0xFF17233C),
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
                style: theme.typography.display.copyWith(
                  color: const Color(0xFFFFFFFF),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Floating navigation and controls over rich media.',
                style: theme.typography.body.copyWith(
                  color: const Color(0xFFDCE5FA),
                ),
              ),
              const SizedBox(height: 32),
              LumenGlassLayer(
                settings: const LumenGlassSettings(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LumenGlassNavigationBar(
                      selectedIndex: _selectedDestination,
                      onDestinationSelected: (index) {
                        setState(() => _selectedDestination = index);
                      },
                      destinations: const [
                        LumenGlassNavigationDestination(
                          icon: Icon(_homeIcon),
                          label: Text('Home'),
                        ),
                        LumenGlassNavigationDestination(
                          icon: Icon(_appsIcon),
                          label: Text('New'),
                        ),
                        LumenGlassNavigationDestination(
                          icon: Icon(_radioIcon),
                          label: Text('Radio'),
                        ),
                        LumenGlassNavigationDestination(
                          icon: Icon(_libraryIcon),
                          label: Text('Library'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: LumenGlassIconButton(
                        icon: const Icon(_searchIcon),
                        tooltip: 'Search',
                        onPressed: () {},
                        size: 64,
                      ),
                    ),
                    const SizedBox(height: 36),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        LumenGlassFloatingControls(
                          children: [
                            LumenGlassIconButton(
                              icon: const Icon(_backIcon),
                              tooltip: 'Back',
                              onPressed: () {},
                            ),
                            LumenGlassIconButton(
                              icon: const Icon(_visibilityIcon),
                              tooltip: 'Preview',
                              onPressed: () {},
                            ),
                          ],
                        ),
                        LumenGlassToolbar(
                          semanticLabel: 'Media actions',
                          children: [
                            LumenButton(
                              onPressed: () {},
                              variant: LumenButtonVariant.ghost,
                              material: const LumenMaterialDefinition(
                                type: LumenMaterialType.solid,
                                color: Color(0x00000000),
                                opacity: 0,
                                border: Border.fromBorderSide(
                                  BorderSide(color: Color(0x00000000)),
                                ),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(999),
                                ),
                                clipContent: false,
                              ),
                              child: const Icon(_shareIcon),
                            ),
                            LumenButton(
                              onPressed: () {},
                              variant: LumenButtonVariant.ghost,
                              material: const LumenMaterialDefinition(
                                type: LumenMaterialType.solid,
                                color: Color(0x00000000),
                                opacity: 0,
                                border: Border.fromBorderSide(
                                  BorderSide(color: Color(0x00000000)),
                                ),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(999),
                                ),
                                clipContent: false,
                              ),
                              child: const Icon(_moreIcon),
                            ),
                          ],
                        ),
                        LumenGlassIconButton(
                          icon: const Icon(_tuneIcon),
                          tooltip: 'Adjust',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'Clear glass over media',
                style: theme.typography.title.copyWith(
                  color: const Color(0xFFFFFFFF),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Use Clear selectively over visual content and preserve '
                'foreground contrast.',
                style: theme.typography.body.copyWith(
                  color: const Color(0xFFDCE5FA),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFEF9A62),
                            Color(0xFFB64E8C),
                            Color(0xFF286A9A),
                          ],
                        ),
                      ),
                    ),
                    const LumenGlassDimming(),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: LumenGlassLayer(
                          settings: const LumenGlassSettings(
                            variant: LumenGlassVariant.clear,
                          ),
                          child: LumenGlassToolbar(
                            variant: LumenGlassVariant.clear,
                            children: [
                              LumenButton(
                                onPressed: () {},
                                variant: LumenButtonVariant.ghost,
                                material: const LumenMaterialDefinition(
                                  type: LumenMaterialType.solid,
                                  color: Color(0x00000000),
                                  opacity: 0,
                                  border: Border.fromBorderSide(
                                    BorderSide(color: Color(0x00000000)),
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(999),
                                  ),
                                  clipContent: false,
                                ),
                                child: const Text('Open media'),
                              ),
                              LumenGlassIconButton(
                                icon: const Icon(_moreIcon),
                                tooltip: 'More media actions',
                                onPressed: () {},
                                variant: LumenGlassVariant.clear,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
