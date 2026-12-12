import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/data/DTOs/language_dto.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/profile_providers.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/widgets/buttons/primary_button.dart';
import 'package:eiga_v2/widgets/cards/language_localization_card.dart';
import 'package:eiga_v2/widgets/logo/mini_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class CreateProfileSubScreen extends HookConsumerWidget {
  const CreateProfileSubScreen({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slot = useState(LangSlot.original);
    final languageService = ref.watch(languageServiceProvider);
    final draft = ref.watch(profileDraftProvider);

    final originalList = useMemoized(() {
      return [...languageService.getOriginalLanguages()]
        ..sort((a, b) => a.name.compareTo(b.name));
    }, [languageService]);

    final translationList = useMemoized(() {
      return [...languageService.getTranslationLanguages()]
        ..sort((a, b) => a.name.compareTo(b.name));
    }, [languageService]);

    final isOriginalSlot = slot.value == LangSlot.original;
    final items = isOriginalSlot ? originalList : translationList;
    final activeCode = isOriginalSlot ? draft.originalCode : draft.translationCode;
    final otherCode = isOriginalSlot ? draft.translationCode : draft.originalCode;

    final canSwap = originalList.any(
          (l) => l.code.toLowerCase() == draft.translationCode.toLowerCase(),
        ) &&
        translationList.any(
          (l) => l.code.toLowerCase() == draft.originalCode.toLowerCase(),
        );

    String titleOf(String code, List<LanguageDTO> list) {
      if (code.isEmpty) return ref.text(AppTextKey.select);
      for (final lang in list) {
        if (lang.code.toLowerCase() == code.toLowerCase()) return lang.name;
      }
      return code.toUpperCase();
    }

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Center(child: MiniLogo(size: 44)),
          const SizedBox(height: 32),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      ref.text(AppTextKey.create_profile),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: context.colors.textPrimary,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isOriginalSlot
                          ? ref.text(AppTextKey.choose_original_hint)
                          : ref.text(AppTextKey.choose_translation_hint),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.colors.textPrimary.withValues(alpha: 0.65),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _LanguagePairSwitcher(
                      activeSlot: slot.value,
                      originalLabel: ref.text(AppTextKey.original),
                      translationLabel: ref.text(AppTextKey.translation),
                      originalTitle: titleOf(draft.originalCode, originalList),
                      translationTitle: titleOf(draft.translationCode, translationList),
                      canSwap: canSwap,
                      onSelectSlot: (selected) => slot.value = selected,
                      onSwap: () => ref.read(profileDraftProvider.notifier).swap(),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black,
                            Colors.black,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.03, 0.93, 1.0],
                        ).createShader(rect),
                        child: ListView.separated(
                          key: ValueKey(slot.value),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isActive =
                                activeCode.toLowerCase() == item.code.toLowerCase();
                            final isInOtherSlot = otherCode.isNotEmpty &&
                                otherCode.toLowerCase() == item.code.toLowerCase();

                            String? caption;
                            if (isInOtherSlot) {
                              if (canSwap) {
                                caption = ref.text(
                                  isOriginalSlot
                                      ? AppTextKey.swap_with_translation
                                      : AppTextKey.swap_with_original,
                                );
                              } else {
                                caption = ref.text(
                                  isOriginalSlot
                                      ? AppTextKey.used_as_translation
                                      : AppTextKey.used_as_original,
                                );
                              }
                            }

                            return LanguageLocalizationCard(
                              item: item,
                              isActive: isActive,
                              isSwapTarget: isInOtherSlot && canSwap,
                              caption: caption,
                              onTap: () => ref
                                  .read(profileDraftProvider.notifier)
                                  .select(slot.value, item.code, canSwap: canSwap),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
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
                  if (draft.isValid) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        text: ref.text(AppTextKey.next_button),
                        onPressed: onNext,
                        icon: Icons.arrow_forward_rounded,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePairSwitcher extends StatelessWidget {
  const _LanguagePairSwitcher({
    required this.activeSlot,
    required this.originalLabel,
    required this.translationLabel,
    required this.originalTitle,
    required this.translationTitle,
    required this.canSwap,
    required this.onSelectSlot,
    required this.onSwap,
  });

  final LangSlot activeSlot;
  final String originalLabel;
  final String translationLabel;
  final String originalTitle;
  final String translationTitle;
  final bool canSwap;
  final ValueChanged<LangSlot> onSelectSlot;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceGlass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = (constraints.maxWidth - 8) / 2;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: AppTimings.tabSwitch,
                curve: AppTimings.snappyCurve,
                left: activeSlot == LangSlot.original ? 0 : tabWidth,
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.auroraBlobPurple.withValues(alpha: 0.9),
                        colors.auroraBlobBlue.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color.fromRGBO(196, 181, 253, 0.6),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.auroraBlobIndigo.withValues(alpha: 0.75),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _SlotTab(
                      label: originalLabel,
                      title: originalTitle,
                      onTap: () => onSelectSlot(LangSlot.original),
                    ),
                  ),
                  Expanded(
                    child: _SlotTab(
                      label: translationLabel,
                      title: translationTitle,
                      onTap: () => onSelectSlot(LangSlot.translation),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: canSwap ? onSwap : null,
                  child: Opacity(
                    opacity: canSwap ? 1.0 : 0.45,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1440),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.3),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SlotTab extends StatelessWidget {
  const _SlotTab({
    required this.label,
    required this.title,
    required this.onTap,
  });

  final String label;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
