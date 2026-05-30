import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Controls bottom navigation bar visibility.
/// Updated by LearnPage/ExamsPage when quiz is active.
final navBarVisibleProvider =
    NotifierProvider<NavBarVisibleNotifier, bool>(NavBarVisibleNotifier.new);

class NavBarVisibleNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool value) => state = value;
}
