import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class BlurFade extends StatelessWidget {
  const BlurFade({
    super.key,
    required this.opacity,
    required this.child,
    this.blur = 0.0,
    this.dy = 0.0,
    this.scale = 1.0,
  });

  final double opacity;
  final double blur;
  final double dy;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final safeOpacity = opacity.clamp(0.0, 1.0);
    if (safeOpacity <= 0.0) {
      return Opacity(opacity: 0.0, child: child);
    }

    Widget result = child;

    if (blur > 0.01) {
      result = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: TileMode.decal,
        ),
        child: result,
      );
    }

    if (scale != 1.0) {
      result = Transform.scale(scale: scale, child: result);
    }

    if (dy != 0.0) {
      result = Transform.translate(offset: Offset(0, dy), child: result);
    }

    return Opacity(opacity: safeOpacity, child: result);
  }
}

extension AnimationTimelineX on Animation<double> {
  Animation<double> segment({
    required int startMs,
    required int durationMs,
    required int totalMs,
    Curve curve = const Cubic(0.16, 1, 0.3, 1),
  }) {
    final begin = (startMs / totalMs).clamp(0.0, 1.0);
    final end = ((startMs + durationMs) / totalMs).clamp(begin, 1.0);

    return drive(
      CurveTween(curve: Interval(begin, end, curve: curve)),
    );
  }
}
