import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/profile_providers.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/screens/settings_sub_screens/gemini_key_screen.dart';
import 'package:eiga_v2/screens/settings_sub_screens/jimaku_key_screen.dart';
import 'package:eiga_v2/widgets/buttons/primary_button.dart';
import 'package:eiga_v2/widgets/cards/gemini_card.dart';
import 'package:eiga_v2/widgets/cards/jimaku_card.dart';
import 'package:eiga_v2/widgets/logo/mini_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ProcessingCardsSubScreen extends HookConsumerWidget {
  const ProcessingCardsSubScreen({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageService = ref.watch(languageServiceProvider);
    final draft = ref.watch(profileDraftProvider);
    final activeCards = useMemoized(() {
      return languageService.getProcessingCardsForLanguage(draft.originalCode);
    }, [languageService, draft.originalCode]);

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
                      ref.text(AppTextKey.processing_models_title),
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
                      ref.text(AppTextKey.processing_models_subtitle),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.colors.textPrimary.withValues(alpha: 0.65),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: activeCards.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final card = activeCards[index];

                          void handleTap() {
                            ref.read(profileDraftProvider.notifier).selectEngine(card.id);

                            if (card.designVariant == 'gemini') {
                              Navigator.push(context, GeminiKeyScreen.route());
                            } else {
                              Navigator.push(context, JimakuKeyScreen.route());
                            }
                          }

                          if (card.designVariant == 'gemini') {
                            return GeminiCard(
                              title: ref.text(card.titleKey),
                              subtitle: ref.text(card.descriptionKey),
                              tag: ref.text(card.tagKey),
                              onTap: handleTap,
                            );
                          } else {
                            return JimakuCard(
                              title: ref.text(card.titleKey),
                              subtitle: ref.text(card.descriptionKey),
                              tag: ref.text(card.tagKey),
                              onTap: handleTap,
                            );
                          }
                        },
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      text: ref.text(AppTextKey.finish_button),
                      onPressed: onNext,
                      icon: Icons.check_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
