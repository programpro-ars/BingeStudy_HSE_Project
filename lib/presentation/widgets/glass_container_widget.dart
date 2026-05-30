import 'dart:ui';
import 'package:flutter/widgets.dart';

/// Glass blur wrapper that applies [BackdropFilter] with Gaussian blur.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double sigma;
  final BorderRadius borderRadius;

  const GlassContainer({
    super.key,
    required this.child,
    this.sigma = 15,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: child,
      ),
    );
  }
}
