import 'dart:ui' as ui;

import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/theme/app_gradients.dart';
import 'package:eiga_v2/app/theme/app_typography.dart';
import 'package:eiga_v2/widgets/animation/blur_fade.dart';
import 'package:eiga_v2/widgets/text/gradient_text.dart';
import 'package:flutter/material.dart';

class EigaLogoAnimation extends StatelessWidget {
  const EigaLogoAnimation({
    super.key,
    required this.master,
    required this.totalMs,
    this.fontSize,
    this.enableExit = true,
    this.outStartMs = WelcomeTimings.outStartMs,
    this.outDurationMs = WelcomeTimings.logoOutDurationMs,
    this.transitionLift = 0.15,
    this.transitionBlur = 14.0,
  });

  final Animation<double> master;
  final int totalMs;
  final double? fontSize;
  final bool enableExit;
  final int outStartMs;
  final int outDurationMs;
  final double transitionLift;
  final double transitionBlur;

  static double _measureWidth(String text, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = tp.width;
    tp.dispose();
    return width;
  }

  static double _baselineOffset(String text, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.dispose();
    return baseline;
  }

  @override
  Widget build(BuildContext context) {
    final fs = fontSize ?? (MediaQuery.sizeOf(context).width * 0.24).clamp(64.0, 128.0);

    final latinStyle = AppTypography.display.copyWith(
      fontFamily: AppTypography.fontSans,
      fontSize: fs,
      fontWeight: FontWeight.w700,
      letterSpacing: -fs * 0.025,
      height: 1.0,
    );
    final jpStyle = latinStyle.copyWith(
      fontFamily: AppTypography.fontJp,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    );

    final aWidth = _measureWidth('a', latinStyle);
    final jpWidth = _measureWidth('あ', jpStyle);
    final jpShift = _baselineOffset('a', latinStyle) - _baselineOffset('あ', jpStyle);
    final baseColor = AppTypography.display.color ?? Colors.white;

    final letterAnims = [
      for (final start in WelcomeTimings.letterStartsMs)
        master.segment(
          startMs: start,
          durationMs: WelcomeTimings.letterDurationMs,
          totalMs: totalMs,
        ),
    ];

    final swapAnim = master.segment(
      startMs: WelcomeTimings.logoSwapStartMs,
      durationMs: WelcomeTimings.logoSwapDurationMs,
      totalMs: totalMs,
      curve: AppTimings.smoothCurve,
    );

    final outAnim = enableExit
        ? master.segment(
            startMs: outStartMs,
            durationMs: outDurationMs,
            totalMs: totalMs,
            curve: AppTimings.smoothCurve,
          )
        : const AlwaysStoppedAnimation<double>(0.0);

    const letters = ['e', 'i', 'g'];

    return AnimatedBuilder(
      animation: master,
      builder: (context, _) {
        final outVal = outAnim.value;
        final swapVal = swapAnim.value;
        final slotWidth = ui.lerpDouble(aWidth, jpWidth, swapVal)!;

        return BlurFade(
          opacity: 1.0 - outVal,
          blur: transitionBlur * outVal,
          dy: -fs * transitionLift * outVal,
          scale: 1.0 + (outVal * 0.06),
          child: SizedBox(
            height: fs * 1.5,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // "eig": білий текст + поступова заливка градієнтом зліва направо
                Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: fs * 0.2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < letters.length; i++)
                            BlurFade(
                              opacity: letterAnims[i].value,
                              blur: 16.0 * (1.0 - letterAnims[i].value),
                              scale: 0.9 + (0.1 * letterAnims[i].value),
                              child: Text(
                                letters[i],
                                style: latinStyle.copyWith(color: baseColor),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (swapVal > 0)
                      ClipRect(
                        clipper: _WipeClipper(swapVal),
                        child: ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: AppGradients.textIcon.createShader,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: fs * 0.2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final ch in letters)
                                  Text(
                                    ch,
                                    style: latinStyle.copyWith(color: Colors.white),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                // Останній символ: "a" плавно змінюється на "あ"
                SizedBox(
                  width: slotWidth,
                  height: fs * 1.5,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      BlurFade(
                        opacity: (1.0 - swapVal * 1.5).clamp(0.0, 1.0),
                        dy: swapVal * -fs * 0.4,
                        scale: 1.0 - (swapVal * 0.15),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: fs * 0.2),
                          child: Text(
                            'a',
                            style: latinStyle.copyWith(color: baseColor),
                          ),
                        ),
                      ),
                      BlurFade(
                        opacity: ((swapVal - 0.2) * 1.43).clamp(0.0, 1.0),
                        dy: (1.0 - swapVal) * fs * 0.4 + jpShift,
                        scale: 0.85 + (swapVal * 0.15),
                        child: GradientText(
                          'あ',
                          style: jpStyle,
                          gradient: AppGradients.textIcon,
                          padding: EdgeInsets.symmetric(vertical: fs * 0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) {
    final left = -size.width * 0.2;
    final fullRight = size.width * 1.2;
    return Rect.fromLTRB(
      left,
      -size.height * 0.6,
      left + (fullRight - left) * progress,
      size.height * 1.6,
    );
  }

  @override
  bool shouldReclip(covariant _WipeClipper old) => old.progress != progress;
}
