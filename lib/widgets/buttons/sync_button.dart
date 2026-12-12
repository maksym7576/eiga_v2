import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SyncButton extends ConsumerWidget {
  const SyncButton({
    super.key,
    this.needsSync = false,
    this.onSync,
  });

  final bool needsSync;
  final Future<void> Function()? onSync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final tooltipText = ref.text(needsSync ? AppTextKey.sync_needed : AppTextKey.up_to_date);

    return Tooltip(
      message: tooltipText,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (onSync != null) {
              await onSync!();
            } else {
              await Future.delayed(const Duration(milliseconds: 600));
            }
          },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceGlass,
              border: Border.all(
                color: needsSync ? colors.auroraBlobSky : colors.borderStrong,
                width: 1.5,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.sync_rounded,
                  size: 20,
                  color: needsSync ? colors.auroraBlobSky : colors.textPrimary,
                ),
                if (needsSync)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.auroraBlobSky,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
