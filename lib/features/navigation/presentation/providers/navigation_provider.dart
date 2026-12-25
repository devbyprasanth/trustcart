import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tab indices for the main navigation shell.
class AppTab {
  const AppTab._();

  static const int home = 0;
  static const int category = 1;
  static const int cart = 2;
  static const int profile = 3;
}

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => AppTab.home;

  void select(int index) => state = index;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);
