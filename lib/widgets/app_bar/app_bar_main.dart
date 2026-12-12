import 'package:eiga_v2/widgets/buttons/language_profile_button.dart';
import 'package:eiga_v2/widgets/buttons/settings_button.dart';
import 'package:eiga_v2/widgets/buttons/sync_button.dart';
import 'package:eiga_v2/widgets/logo/logo.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AppBarMain extends ConsumerWidget implements PreferredSizeWidget {
  const AppBarMain({
    super.key,
    this.needsSync = false,
    this.onSync,
    this.onSettings,
    this.onAddProfile,
  });

  final bool needsSync;
  final Future<void> Function()? onSync;
  final VoidCallback? onSettings;
  final VoidCallback? onAddProfile;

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
            children: [
              const Logo(size: 28),
              const Spacer(),
              LanguageProfileButton(onAddProfile: onAddProfile),
              const SizedBox(width: 6),
              SyncButton(
                needsSync: needsSync,
                onSync: onSync,
              ),
              const SizedBox(width: 6),
              SettingsButton(
                onPressed: onSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
