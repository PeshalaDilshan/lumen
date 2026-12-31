import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() => runApp(const LumenExampleApp());

class LumenExampleApp extends StatefulWidget {
  const LumenExampleApp({super.key});

  @override
  State<LumenExampleApp> createState() => _LumenExampleAppState();
}

class _LumenExampleAppState extends State<LumenExampleApp> {
  LumenStyle _style = LumenStyle.lumen;
  LumenThemeMode _mode = LumenThemeMode.light;
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    return LumenApp(
      theme: LumenThemeData.light(style: _style),
      darkTheme: LumenThemeData.dark(style: _style),
      themeMode: _mode,
      home: Builder(
        builder: (context) {
          final theme = LumenTheme.of(context);
          return ColoredBox(
            color: theme.colors.background,
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(theme.spacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Lumen package example',
                        style: theme.typography.display.copyWith(
                          color: theme.colors.foreground,
                        ),
                      ),
                      SizedBox(height: theme.spacing.sm),
                      Text(
                        'A small consumer app using the public package barrel.',
                        style: theme.typography.body.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                      SizedBox(height: theme.spacing.xl),
                      LumenSelect<LumenStyle>(
                        value: _style,
                        width: 220,
                        options: LumenStyle.values
                            .map(
                              (style) => LumenSelectOption(
                                value: style,
                                label: style.name,
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (style) {
                          if (style != null) setState(() => _style = style);
                        },
                      ),
                      SizedBox(height: theme.spacing.sm),
                      LumenButton(
                        variant: LumenButtonVariant.outline,
                        onPressed: () => setState(() {
                          _mode = _mode == LumenThemeMode.light
                              ? LumenThemeMode.dark
                              : LumenThemeMode.light;
                        }),
                        child: Text(
                          _mode == LumenThemeMode.light
                              ? 'Switch to dark theme'
                              : 'Switch to light theme',
                        ),
                      ),
                      SizedBox(height: theme.spacing.xl),
                      LumenCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const LumenBadge(
                              variant: LumenBadgeVariant.primary,
                              child: Text('READY'),
                            ),
                            SizedBox(height: theme.spacing.md),
                            LumenButton(
                              onPressed: () => setState(() => _started = true),
                              child: Text(
                                _started ? 'Ready to build' : 'Get started',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
