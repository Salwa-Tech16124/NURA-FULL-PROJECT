import 'package:flutter/foundation.dart';

class DashboardState {
  DashboardState._internal();
  static final DashboardState instance = DashboardState._internal();

  final ValueNotifier<int> _notifier = ValueNotifier<int>(0);

  void notify() {
    _notifier.value = _notifier.value + 1;
  }

  void addListener(VoidCallback listener) => _notifier.addListener(listener);
  void removeListener(VoidCallback listener) => _notifier.removeListener(listener);
}
