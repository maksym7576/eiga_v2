import 'dart:math' as math;
import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/profile_providers.dart';
import 'package:eiga_v2/widgets/profile/language_profiles_popover.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LanguageProfileButton extends ConsumerStatefulWidget {
  const LanguageProfileButton({
    super.key,
    this.onAddProfile,
  });

  final VoidCallback? onAddProfile;

  @override
  ConsumerState<LanguageProfileButton> createState() =>
      _LanguageProfileButtonState();
}

class _LanguageProfileButtonState extends ConsumerState<LanguageProfileButton> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();

  void _close() {
    if (_portal.isShowing) _portal.hide();
  }

  void _activate(LanguageProfile profile) {
    ref.read(languageProfilesProvider.notifier).activateProfile(profile.id);
    _close();
  }

  void _delete(LanguageProfile profile) {
    ref.read(languageProfilesProvider.notifier).deleteProfile(profile.id);
  }

  void _handleAdd() {
    _close();
    if (widget.onAddProfile != null) {
      widget.onAddProfile!();
    }
  }

  Widget _buildOverlay(BuildContext context) {
    final width = math.min(280.0, MediaQuery.sizeOf(context).width - 32);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
          ),
        ),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 8),
          child: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: width,
              child: LanguageProfilesPopover(
                onSelect: _activate,
                onDelete: _delete,
                onAdd: _handleAdd,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeProfile = ref.watch(activeProfileProvider);
    final label = activeProfile != null
        ? activeProfile.label
        : ref.text(AppTextKey.add_profile);

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _buildOverlay,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _portal.toggle,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: colors.surfaceGlass,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.borderStrong, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
