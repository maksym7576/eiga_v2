import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/app_typography.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/widgets/animation/blur_fade.dart';
import 'package:eiga_v2/widgets/buttons/primary_button.dart';
import 'package:eiga_v2/widgets/logo/eiga_logo_animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class WelcomeSubScreen extends HookConsumerWidget {
  const WelcomeSubScreen({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final master = useAnimationController(
      duration: const Duration(milliseconds: WelcomeTimings.totalMs),
    );

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) master.forward();
      });
      return null;
    }, [master]);

    final fs = _WelcomeLayout.heroFontSize(context);

    final helloAnim = master.segment(
      startMs: WelcomeTimings.helloStartMs,
      durationMs: WelcomeTimings.helloDurationMs,
      totalMs: WelcomeTimings.totalMs,
    );
    final taglineInAnim = master.segment(
      startMs: WelcomeTimings.taglineInStartMs,
      durationMs: WelcomeTimings.taglineInDurationMs,
      totalMs: WelcomeTimings.totalMs,
    );
    final taglineOutAnim = master.segment(
      startMs: WelcomeTimings.outStartMs,
      durationMs: WelcomeTimings.taglineOutDurationMs,
      totalMs: WelcomeTimings.totalMs,
    );
    final buttonsAnim = master.segment(
      startMs: WelcomeTimings.buttonStartMs,
      durationMs: WelcomeTimings.buttonDurationMs,
      totalMs: WelcomeTimings.totalMs,
    );

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: fs * 1.5,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        EigaLogoAnimation(
                          master: master,
                          totalMs: WelcomeTimings.totalMs,
                          fontSize: fs,
                          outStartMs: WelcomeTimings.outStartMs,
                          outDurationMs: WelcomeTimings.logoOutDurationMs,
                          transitionLift: _WelcomeLayout.transitionLift,
                          transitionBlur: _WelcomeLayout.transitionBlur,
                        ),
                        AnimatedBuilder(
                          animation: helloAnim,
                          builder: (context, child) {
                            final t = helloAnim.value;
                            return BlurFade(
                              opacity: t,
                              blur: _WelcomeLayout.transitionBlur * (1 - t),
                              dy: fs * _WelcomeLayout.transitionLift * (1 - t),
                              scale: 0.95 + 0.05 * t,
                              child: child!,
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: fs * 0.2,
                              horizontal: fs * 0.06,
                            ),
                            child: Text(
                              ref.text(AppTextKey.hello),
                              maxLines: 1,
                              softWrap: false,
                              textAlign: TextAlign.center,
                              style: AppTypography.display.copyWith(
                                fontSize: fs,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -fs * 0.025,
                                height: 1.0,
                                color: Colors.cyanAccent,
                                fontFamilyFallback: const [AppTypography.fontJp],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, fs * _WelcomeLayout.taglineGap),
                    child: AnimatedBuilder(
                      animation: master,
                      builder: (context, child) {
                        final tIn = taglineInAnim.value;
                        final tOut = taglineOutAnim.value;
                        return BlurFade(
                          opacity: tIn * (1 - tOut),
                          blur: 10 * (1 - tIn) + 8 * tOut,
                          dy: 10 * (1 - tIn) - 8 * tOut,
                          child: child!,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: 24,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            ref.text(AppTextKey.tagline),
                            maxLines: 1,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: AppTypography.subtitle.copyWith(
                              fontSize: _WelcomeLayout.taglineFontSize(context),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              height: 1.2,
                              color: Colors.white.withAlpha(191),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 56),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: AnimatedBuilder(
                animation: buttonsAnim,
                builder: (context, child) {
                  final t = buttonsAnim.value;
                  return IgnorePointer(
                    ignoring: t < 0.6,
                    child: BlurFade(
                      opacity: t,
                      dy: 18.0 * (1 - t),
                      child: child!,
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        text: ref.text(AppTextKey.back_button),
                        onPressed: onBack,
                        icon: Icons.arrow_back_rounded,
                        isIconLeading: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        text: ref.text(AppTextKey.next_button),
                        onPressed: onNext,
                        icon: Icons.arrow_forward_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class _WelcomeLayout {
  static const double transitionLift = 0.15;
  static const double transitionBlur = 14.0;
  static const double taglineGap = -0.05;

  static double heroFontSize(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (w * 0.24).clamp(64.0, 128.0);
  }

  static double taglineFontSize(BuildContext context) {
    return (heroFontSize(context) * 0.14).clamp(13.0, 18.0);
  }
}
