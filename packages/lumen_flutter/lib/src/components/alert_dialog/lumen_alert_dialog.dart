import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';
import '../dialog/lumen_dialog.dart';

/// A response-oriented dialog that cannot be dismissed by tapping its barrier.
///
/// The caller owns action effects and should close the route from an action
/// callback when the response has been handled.
class LumenAlertDialog extends StatelessWidget {
  const LumenAlertDialog({
    required this.title,
    required this.actions,
    this.description,
    this.media,
    this.content,
    this.width = 440,
    this.semanticLabel = 'Alert dialog',
    super.key,
  });

  final Widget title;
  final Widget? description;
  final Widget? media;
  final Widget? content;
  final List<Widget> actions;
  final double width;
  final String semanticLabel;

  /// Shows an alert dialog with outside-barrier dismissal disabled.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool useRootNavigator = true,
  }) {
    return LumenDialog.show<T>(
      context: context,
      builder: builder,
      barrierDismissible: false,
      barrierLabel: 'Alert dialog',
      useRootNavigator: useRootNavigator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final dialogTitle = media == null
        ? title
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconTheme(
                  data: IconThemeData(
                    color: theme.colors.foreground,
                    size: 32,
                  ),
                  child: media!,
                ),
              ),
              SizedBox(height: theme.spacing.sm),
              title,
            ],
          );

    return LumenDialog(
      title: dialogTitle,
      description: description,
      content: content,
      actions: actions,
      width: width,
      semanticLabel: semanticLabel,
    );
  }
}

/// A primary or destructive response button for [LumenAlertDialog].
class LumenAlertDialogAction extends StatelessWidget {
  const LumenAlertDialogAction({
    required this.onPressed,
    required this.child,
    this.variant = LumenButtonVariant.primary,
    this.size = LumenButtonSize.medium,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final LumenButtonVariant variant;
  final LumenButtonSize size;

  @override
  Widget build(BuildContext context) {
    return LumenButton(
      onPressed: onPressed,
      variant: variant,
      size: size,
      child: child,
    );
  }
}

/// An outline response button for [LumenAlertDialog].
class LumenAlertDialogCancel extends StatelessWidget {
  const LumenAlertDialogCancel({
    required this.onPressed,
    required this.child,
    this.size = LumenButtonSize.medium,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final LumenButtonSize size;

  @override
  Widget build(BuildContext context) {
    return LumenButton(
      onPressed: onPressed,
      variant: LumenButtonVariant.outline,
      size: size,
      child: child,
    );
  }
}
