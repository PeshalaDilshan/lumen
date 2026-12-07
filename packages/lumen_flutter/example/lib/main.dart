import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  runApp(
    LumenApp(
      theme: LumenThemeData.light(style: LumenStyle.lumen),
      darkTheme: LumenThemeData.dark(style: LumenStyle.lumen),
      home: const LumenExampleScreen(),
    ),
  );
}

class LumenExampleScreen extends StatelessWidget {
  const LumenExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return ColoredBox(
      color: theme.colors.background,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lumen', style: theme.typography.display),
              SizedBox(height: theme.spacing.sm),
              Text(
                'A clearer foundation for Flutter interfaces.',
                style: theme.typography.body,
              ),
              SizedBox(height: theme.spacing.xl),
              Wrap(
                spacing: theme.spacing.sm,
                runSpacing: theme.spacing.sm,
                children: [
                  LumenButton(
                    onPressed: () {},
                    child: const Text('Get started'),
                  ),
                  LumenButton(
                    variant: LumenButtonVariant.secondary,
                    onPressed: () {},
                    child: const Text('Explore'),
                  ),
                  LumenButton(
                    variant: LumenButtonVariant.outline,
                    onPressed: () {},
                    child: const Text('Documentation'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
