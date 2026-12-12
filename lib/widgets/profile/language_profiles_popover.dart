import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LanguageProfilesPopover extends ConsumerWidget {
  const LanguageProfilesPopover({
    super.key,
    required this.onSelect,
    required this.onAdd,
    this.onDelete,
  });

  final ValueChanged<LanguageProfile> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<LanguageProfile>? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final profiles = ref.watch(languageProfilesProvider);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color.fromRGBO(20, 14, 45, 0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.borderStrong, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  ref.text(AppTextKey.profiles),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemCount: profiles.length,
                separatorBuilder: (_, index) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final profile = profiles[index];
                  final isActive = profile.isActive;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onSelect(profile),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? colors.auroraBlobPurple.withValues(alpha: 0.3)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isActive
                              ? Border.all(
                                  color: colors.auroraBlobPurple.withValues(alpha: 0.6),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.subtitles_outlined,
                              size: 18,
                              color: isActive ? Colors.white : colors.textPrimary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                profile.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      isActive ? FontWeight.bold : FontWeight.w500,
                                  color: isActive ? Colors.white : colors.textPrimary,
                                ),
                              ),
                            ),
                            if (isActive)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.auroraBlobSky,
                                ),
                              ),
                            if (!isActive && onDelete != null && profiles.length > 1)
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                                onPressed: () => onDelete!(profile),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: Colors.white.withValues(alpha: 0.12),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onAdd,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        size: 18,
                        color: colors.auroraBlobSky,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        ref.text(AppTextKey.add_profile),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.auroraBlobSky,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
