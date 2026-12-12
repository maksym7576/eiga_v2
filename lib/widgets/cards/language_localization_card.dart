import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/theme/app_typography.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:flutter/material.dart';

import '../../data/DTOs/language_dto.dart';

class LanguageLocalizationCard extends StatelessWidget {
  const LanguageLocalizationCard({
    super.key,
    required this.item,
    required this.isActive,
    required this.onTap,
    this.caption,
    this.enabled = true,
    this.isSwapTarget = false,
  });

  final LanguageDTO item;
  final bool isActive;
  final VoidCallback onTap;
  final String? caption;
  final bool enabled;
  final bool isSwapTarget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final showSwap = isSwapTarget && !isActive && enabled;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: AppTimings.cardSelect,
            curve: AppTimings.snappyCurve,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [
                        colors.auroraBlobPurple.withValues(alpha: 0.8),
                        colors.auroraBlobIndigo.withValues(alpha: 0.8),
                      ],
                    )
                  : null,
              color: isActive ? null : colors.surfaceGlass,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isActive
                    ? colors.logoShadow
                    : showSwap
                        ? colors.auroraBlobIndigo.withValues(alpha: 0.48)
                        : colors.borderStrong,
                width: 1.5,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: colors.auroraBlobPurple.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.code.toLowerCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isActive ? Colors.white : colors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.subtitle.isNotEmpty ? item.subtitle : item.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.65),
                          height: 1.2,
                        ),
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          caption!,
                          style: TextStyle(
                            fontFamily: AppTypography.fontSans,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.15,
                            color: showSwap
                                ? Colors.white.withValues(alpha: 0.65)
                                : Colors.white.withValues(alpha: 0.5),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                if (showSwap)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1.2,
                      ),
                    ),
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      size: 14,
                      color: colors.textPrimary,
                    ),
                  )
                else
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.35),
                        width: 2,
                      ),
                      color: isActive ? Colors.white : Colors.transparent,
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: colors.auroraBlobPurple.withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ]
                          : null,
                    ),
                    child: isActive
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.auroraBlobPurple,
                              ),
                            ),
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
