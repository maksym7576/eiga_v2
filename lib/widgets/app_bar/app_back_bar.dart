import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/navigators/router.dart';
import 'package:eiga_v2/widgets/logo/mini_logo.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AppBarBack extends ConsumerWidget implements PreferredSizeWidget {
  const AppBarBack({
    super.key,
    this.onBack,
    this.actions,
    this.showLogo = true,
  });

  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool showLogo;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (onBack != null) {
                      onBack!();
                    } else if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.home);
                    }
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.surfaceGlass,
                      border: Border.all(
                        color: context.colors.borderStrong,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: context.colors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (actions != null)
                Row(mainAxisSize: MainAxisSize.min, children: actions!)
              else if (showLogo)
                const MiniLogo(size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
