import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../card/lumen_card.dart';

/// Displays selectable source text in a themed, horizontally scrollable block.
class LumenCodeBlock extends StatelessWidget {
  const LumenCodeBlock({
    required this.code,
    this.language,
    this.actions = const [],
    this.wrap = false,
    super.key,
  });

  final String code;
  final String? language;
  final List<Widget> actions;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (language != null || actions.isNotEmpty)
            LumenCodeBlockHeader(language: language, actions: actions),
          Padding(
            padding: EdgeInsets.all(theme.spacing.md),
            child: _LumenCodeBlockContent(code: code, wrap: wrap),
          ),
        ],
      ),
    );
  }
}

/// The optional language label and action row above a code block.
class LumenCodeBlockHeader extends StatelessWidget {
  const LumenCodeBlockHeader({
    this.language,
    this.actions = const [],
    super.key,
  });

  final String? language;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.md,
        vertical: theme.spacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Row(
        children: [
          if (language != null)
            Expanded(
              child: Text(
                language!,
                style: theme.typography.caption.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            )
          else
            const Spacer(),
          if (actions.isNotEmpty)
            Wrap(
              spacing: theme.spacing.xs,
              children: actions,
            ),
        ],
      ),
    );
  }
}

/// Renders code with the platform's selectable-text interaction.
class _LumenCodeBlockContent extends StatelessWidget {
  const _LumenCodeBlockContent({
    required this.code,
    this.wrap = false,
    super.key,
  });

  final String code;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final text = SelectableRegion(
      selectionControls: emptyTextSelectionControls,
      child: Text(
        code,
        style: theme.typography.body.copyWith(
          color: theme.colors.foreground,
          fontFamily: 'monospace',
        ),
      ),
    );
    if (wrap) return text;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: text,
    );
  }
}
