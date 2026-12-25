import 'package:flutter/widgets.dart';

import '../button/lumen_button.dart';

/// A button with an explicit asynchronous loading state.
///
/// The caller owns the operation and sets [isLoading] while it is running.
/// Loading disables pointer and keyboard activation through [LumenButton].
class LumenLoadingButton extends StatelessWidget {
  const LumenLoadingButton({
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.variant = LumenButtonVariant.primary,
    this.size = LumenButtonSize.medium,
    this.fullWidth = false,
    this.autofocus = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final LumenButtonVariant variant;
  final LumenButtonSize size;
  final bool fullWidth;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return LumenButton(
      onPressed: onPressed,
      variant: variant,
      size: size,
      isLoading: isLoading,
      fullWidth: fullWidth,
      autofocus: autofocus,
      child: child,
    );
  }
}
