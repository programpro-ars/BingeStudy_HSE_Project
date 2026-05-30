import 'package:flutter/material.dart';

/// Shows a modal bottom sheet with the app's standard styling.
///
/// Wraps [showModalBottomSheet] with transparent background and
/// scroll-controlled sizing that all sheets in the app use.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    isDismissible: isDismissible,
    barrierColor: barrierColor,
    builder: builder,
  );
}
