import 'dart:async';

import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/theme/app_typography.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:flutter/material.dart';

class Logo extends StatefulWidget {
  const Logo({
    super.key,
    this.size = 28.0,
    this.firstSwapDelay = AppTimings.logoFirstAutoSwap,
    this.swapInterval = AppTimings.logoAutoSwapInterval,
    this.glowColor,
  });

  final double size;
  final Duration firstSwapDelay;
  final Duration swapInterval;
  final Color? glowColor;

  @override
  State<Logo> createState() => _LogoState();
}

class _LogoState extends State<Logo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  Timer? _firstTimer;
  Timer? _periodicTimer;

  bool _isKana = false;

  @override
  void initState() {
    super.initState();

    _firstTimer = Timer(widget.firstSwapDelay, () {
      _swap(true);
      _startPeriodicTimer();
    });
  }

  void _startPeriodicTimer() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(widget.swapInterval, (_) {
      _swap(!_isKana);
    });
  }

  @override
  void dispose() {
    _firstTimer?.cancel();
    _periodicTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _swap(bool toKana) async {
    if (!mounted) return;
    _isKana = toKana;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = toKana ? 1.0 : 0.0;
      return;
    }

    if (toKana) {
      await _controller.animateTo(1.0, curve: AppTimings.snappyCurve);
    } else {
      await _controller.animateTo(0.0, curve: AppTimings.snappyCurve);
    }
  }

  void _handleTap() {
    _swap(!_isKana);
    _startPeriodicTimer();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final colors = context.colors;

    final latinStyle = AppTypography.logo.copyWith(
      fontSize: size,
      height: 1.0,
      letterSpacing: -size * 0.02,
      color: colors.textPrimary,
      shadows: [
        Shadow(
          color: (widget.glowColor ?? colors.logoShadow).withValues(alpha: 0.5),
          blurRadius: 24,
        ),
      ],
    );

    final japaneseStyle = AppTypography.logoJapanese(size: size);

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Semantics(
          label: 'eiga',
          button: true,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('eig', style: latinStyle),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final val = _controller.value;
                  final latinOpacity = (1.0 - val * 1.8).clamp(0.0, 1.0);
                  final kanaOpacity = ((val - 0.2) * 1.8).clamp(0.0, 1.0);

                  final latinOffset = Offset(0, -size * 0.2 * val);
                  final kanaOffset =
                      Offset(0, size * 0.2 * (1.0 - val) + size * 0.09);

                  return Stack(
                    alignment: Alignment.centerLeft,
                    clipBehavior: Clip.none,
                    children: [
                      Opacity(
                        opacity: 0,
                        child: Text('あ', style: japaneseStyle),
                      ),
                      Transform.translate(
                        offset: latinOffset,
                        child: Opacity(
                          opacity: latinOpacity,
                          child: Text('a', style: latinStyle),
                        ),
                      ),
                      Transform.translate(
                        offset: kanaOffset,
                        child: Opacity(
                          opacity: kanaOpacity,
                          child: ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (bounds) =>
                                colors.gradTextCyan.createShader(bounds),
                            child: Text('あ', style: japaneseStyle),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
