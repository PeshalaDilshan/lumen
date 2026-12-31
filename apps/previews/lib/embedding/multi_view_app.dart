import 'dart:ui' show FlutterView;
import 'dart:ui_web' as ui_web;
import 'dart:js_interop';

import 'package:flutter/widgets.dart';

import 'preview_view_builder.dart';
import 'preview_view_data.dart';

class MultiViewApp extends StatefulWidget {
  const MultiViewApp({super.key});

  @override
  State<MultiViewApp> createState() => _MultiViewAppState();
}

class _MultiViewAppState extends State<MultiViewApp>
    with WidgetsBindingObserver {
  Map<Object, Widget> _views = <Object, Widget>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reconcileViews();
  }

  @override
  void didChangeMetrics() => _reconcileViews();

  void _reconcileViews() {
    final next = <Object, Widget>{};
    for (final FlutterView view
        in WidgetsBinding.instance.platformDispatcher.views) {
      next[view.viewId] = _views[view.viewId] ?? _createView(view);
    }
    if (next.length == _views.length && next.keys.every(_views.containsKey)) {
      return;
    }
    setState(() => _views = next);
  }

  Widget _createView(FlutterView view) {
    PreviewViewData? data;
    try {
      data = PreviewViewData.fromInitialData(
        ui_web.views.getInitialData(view.viewId)?.dartify(),
      );
    } on FormatException {
      data = null;
    }
    return View(
      view: view,
      child: PreviewViewBuilder(key: ValueKey(view.viewId), data: data),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ViewCollection(views: _views.values.toList(growable: false));
}
