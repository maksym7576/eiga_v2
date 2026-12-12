import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/navigators/router.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsButton extends ConsumerWidget {
  const SettingsButton({
    super.key,
    this.onPressed,
  });

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Tooltip(
      message: ref.text(AppTextKey.settings),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed ?? () => context.push(AppRoutes.settings),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceGlass,
              border: Border.all(
                color: colors.borderStrong,
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.settings_rounded,
              size: 20,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
