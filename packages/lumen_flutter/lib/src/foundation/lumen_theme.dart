import 'package:flutter/widgets.dart';

import 'lumen_theme_data.dart';

/// Makes [LumenThemeData] available to descendant widgets.
class LumenTheme extends InheritedWidget {
  const LumenTheme({
    required this.data,
    required super.child,
    super.key,
  });

  final LumenThemeData data;

  static LumenThemeData of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<LumenTheme>();
    assert(inherited != null, 'No LumenTheme found in the widget tree.');
    return inherited!.data;
  }

  static LumenThemeData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LumenTheme>()
        ?.data;
  }

  @override
  bool updateShouldNotify(LumenTheme oldWidget) => data != oldWidget.data;
}

/// A minimal app wrapper that does not depend on MaterialApp or CupertinoApp.
class LumenApp extends StatelessWidget {
  const LumenApp({
    required this.home,
    required this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.debugShowCheckedModeBanner = false,
    super.key,
  });

  final Widget home;
  final LumenThemeData theme;
  final LumenThemeData? darkTheme;
  final ThemeMode themeMode;
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: theme.colors.primary,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      builder: (context, child) {
        final platformBrightness =
            MediaQuery.platformBrightnessOf(context);
        final useDark = switch (themeMode) {
          ThemeMode.system => platformBrightness == Brightness.dark,
          ThemeMode.light => false,
          ThemeMode.dark => true,
        };
        final selected = useDark ? (darkTheme ?? theme) : theme;
        return LumenTheme(
          data: selected,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: home,
    );
  }
}
