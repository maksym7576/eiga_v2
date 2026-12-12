

import 'package:flutter/material.dart';

class AppGradients {
  const AppGradients._();

  static const LinearGradient textIcon = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF4FCFF), Color(0xFF8FDCFF)],
    stops: [0.25, 0.80],
  );

  static RadialGradient blob(Color color, {double opacity = 0.9}) {
    return RadialGradient(
      colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
    );
  }
}