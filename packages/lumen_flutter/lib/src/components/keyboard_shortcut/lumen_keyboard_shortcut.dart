import 'package:flutter/widgets.dart';

/// Adds an application-owned keyboard shortcut to a subtree.
///
/// The shortcut is active only while the subtree is in the focus hierarchy;
/// this widget does not install global shortcuts or own navigation.
class LumenKeyboardShortcut extends StatelessWidget {
  const LumenKeyboardShortcut({
    required this.activator,
    required this.onInvoke,
    required this.child,
    super.key,
  });

  final ShortcutActivator activator;
  final VoidCallback onInvoke;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        activator: const ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onInvoke();
              return null;
            },
          ),
        },
        child: child,
      ),
    );
  }
}
