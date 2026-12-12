import 'package:flutter/material.dart';

/// Загальні таймінги інтерфейсу та кліків.
abstract final class AppTimings {
  // ────────── Кліки та переходи UI ──────────
  static const Duration buttonTap = Duration(milliseconds: 100);
  static const Duration cardSelect = Duration(milliseconds: 120);
  static const Duration tabSwitch = Duration(milliseconds: 160);
  static const Duration logoTapSwap = Duration(milliseconds: 150);

  // ────────── Криві ──────────
  static const Curve snappyCurve = Curves.easeOutCubic;
  static const Curve smoothCurve = Cubic(0.4, 0, 0.2, 1);

  // ────────── Фонові та періодичні ──────────
  static const Duration auroraCycle = Duration(seconds: 22);
  static const Duration logoFirstAutoSwap = Duration(seconds: 5);
  static const Duration logoAutoSwapInterval = Duration(seconds: 30);
}

/// Таймінги анімації логотипу та екрана привітання (в мілісекундах).
abstract final class WelcomeTimings {
  static const List<int> letterStartsMs = [0, 70, 140, 210];
  static const int letterDurationMs = 450;

  static const int logoSwapStartMs = 800;
  static const int logoSwapDurationMs = 1100;

  static const int taglineInStartMs = 1650;
  static const int taglineInDurationMs = 500;
  static const int taglineOutDurationMs = 500;
  static const int taglineHoldMs = 1300;

  static const int outStartMs =
      taglineInStartMs + taglineInDurationMs + taglineHoldMs;
  static const int logoOutDurationMs = 650;

  static const int helloStartMs = outStartMs + 150;
  static const int helloDurationMs = 650;

  static const int buttonStartMs = helloStartMs + helloDurationMs - 100;
  static const int buttonDurationMs = 550;

  static const int totalMs = buttonStartMs + buttonDurationMs;
}
