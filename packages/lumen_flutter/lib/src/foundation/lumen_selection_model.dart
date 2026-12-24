import 'package:flutter/foundation.dart';

/// A caller-owned, observable single-selection model for controls and data
/// surfaces that need selection without adopting a state-management package.
class LumenSelectionModel<T> extends ChangeNotifier {
  LumenSelectionModel({T? selected}) : _selected = selected;

  T? _selected;

  T? get selected => _selected;

  bool isSelected(T value) => _selected == value;

  void select(T? value) {
    if (_selected == value) return;
    _selected = value;
    notifyListeners();
  }

  void clear() => select(null);
}
