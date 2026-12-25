import 'package:flutter/widgets.dart';

import 'lumen_button.dart';

/// An icon-only button that requires an accessible name.
class LumenIconButton extends StatelessWidget {
  const LumenIconButton({
    required this.semanticLabel,
    required this.icon,
    required this.onPressed,
    this.enabled = true,
    this.variant = LumenButtonVariant.ghost,
    this.size = LumenButtonSize.medium,
    super.key,
  }) : assert(semanticLabel != '');

  final String semanticLabel;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final LumenButtonVariant variant;
  final LumenButtonSize size;

  @override
  Widget build(BuildContext context) {
    return LumenButton(
      onPressed: enabled ? onPressed : null,
      variant: variant,
      size: size,
      child: Semantics(
        label: semanticLabel,
        child: ExcludeSemantics(child: icon),
      ),
    );
  }
}
