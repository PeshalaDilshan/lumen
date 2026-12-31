import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'preview_theme_update.dart';

export 'preview_theme_update.dart';

final StreamController<PreviewThemeUpdate> _updates =
    StreamController<PreviewThemeUpdate>.broadcast();
bool _listening = false;

Stream<PreviewThemeUpdate> get previewThemeUpdates {
  if (!_listening) {
    _listening = true;
    web.window.addEventListener(
      'lumen-preview-theme',
      ((web.Event event) {
        if (!event.isA<web.CustomEvent>()) return;
        final rawDetail = (event as web.CustomEvent).detail?.dartify();
        if (rawDetail is! Map) return;
        final detail = rawDetail;
        final style = detail['style'];
        final brightness = detail['brightness'];
        const styles = {
          'lumen',
          'slate',
          'mist',
          'ember',
          'sage',
          'mono',
          'aurora',
        };
        if (style is String &&
            styles.contains(style) &&
            (brightness == 'light' || brightness == 'dark')) {
          _updates.add(
            PreviewThemeUpdate(style: style, brightness: brightness as String),
          );
        }
      }).toJS,
    );
  }
  return _updates.stream;
}
