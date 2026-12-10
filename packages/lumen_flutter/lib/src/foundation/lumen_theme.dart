import 'package:flutter/widgets.dart';

import 'lumen_theme_data.dart';

/// App-level brightness selection for [LumenApp].
enum LumenThemeMode { system, light, dark }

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
    this.themeMode = LumenThemeMode.system,
    this.debugShowCheckedModeBanner = false,
    super.key,
  });

  final Widget home;
  final LumenThemeData theme;
  final LumenThemeData? darkTheme;
  final LumenThemeMode themeMode;
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: theme.colors.primary,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            child,
      ),
      builder: (context, child) {
        final platformBrightness =
            MediaQuery.platformBrightnessOf(context);
        final useDark = switch (themeMode) {
          LumenThemeMode.system => platformBrightness == Brightness.dark,
          LumenThemeMode.light => false,
          LumenThemeMode.dark => true,
        };
        final selected = useDark ? (darkTheme ?? theme) : theme;
        final respectsReducedMotion =
            MediaQuery.of(context).disableAnimations;
        final effectiveTheme = respectsReducedMotion && !selected.reduceMotion
            ? selected.copyWith(reduceMotion: true)
            : selected;
        return LumenTheme(
          data: effectiveTheme,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: home,
    );
  }
}
