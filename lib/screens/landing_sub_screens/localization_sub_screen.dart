import 'package:eiga_v2/app/app_configs.dart';
import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/services/app_config_service.dart';
import 'package:eiga_v2/widgets/buttons/primary_button.dart';
import 'package:eiga_v2/widgets/cards/language_localization_card.dart';
import 'package:eiga_v2/widgets/logo/mini_logo.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:eiga_v2/app/theme/colors.dart';

import '../../data/DTOs/language_dto.dart';

class LocalizationSubScreen extends HookConsumerWidget {
  const LocalizationSubScreen({super.key, required this.onNext});

  final ValueChanged<LanguageDTO> onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appConfigService = ref.read(appConfigServiceProvider);
    final languageService = ref.read(languageServiceProvider);

    final initialLang = useMemoized(
      () => languageService.getLanguageByCode(appConfigService.appLanguage),
    );

    final selectedLanguage = useState<LanguageDTO?>(initialLang);

    final searchController = useTextEditingController();
    final searchQuery = useListenable(
      searchController,
    ).text.trim().toLowerCase();

    final allLanguages = languageService.getLanguagesByLocalization();

    final filteredLanguages = useMemoized(() {
      if (searchQuery.isEmpty) return allLanguages;
      return allLanguages.where((lang) {
        final nameMatches = lang.name.toLowerCase().contains(searchQuery);
        final subtitleMatches = lang.subtitle.toLowerCase().contains(
          searchQuery,
        );
        final codeMatches = lang.code.toLowerCase().contains(searchQuery);
        return nameMatches || subtitleMatches || codeMatches;
      }).toList();
    }, [searchQuery, allLanguages]);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Center(child: MiniLogo(size: 44)),
            const SizedBox(height: 32),

            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  children: [
                    Text(
                      ref.text(AppTextKey.app_language),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors().textPrimary,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ref.text(AppTextKey.choose_interface_language),
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors().textPrimary.withOpacity(0.65),
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: searchController,
                      style: TextStyle(
                        color: AppColors().textPrimary,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: ref.text(AppTextKey.search),
                        hintStyle: TextStyle(
                          color: AppColors().textPrimary.withOpacity(0.65),
                          fontSize: 15,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors().textPrimary,
                        ),
                        filled: true,
                        fillColor: AppColors().textPrimary.withOpacity(0.08),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors().textPrimary.withOpacity(0.12),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors().textPrimary.withOpacity(0.12),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors().textPrimary.withOpacity(0.12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Expanded(
                      child: filteredLanguages.isEmpty
                          ? Center(
                              child: Text(
                                ref.text(AppTextKey.no_results_title),
                                style: TextStyle(
                                  color: context.colors.textPrimary.withOpacity(
                                    0.5,
                                  ),
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filteredLanguages.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final lang = filteredLanguages[index];
                                final isSelected =
                                    selectedLanguage.value?.code == lang.code;

                                return LanguageLocalizationCard(
                                  item: lang,
                                  isActive: isSelected,
                                  onTap: () async {
                                    selectedLanguage.value = lang;
                                    await appConfigService.set(
                                      AppConfigs.appLanguage,
                                      lang.code,
                                    );
                                    ref.invalidate(currentLanguageProvider);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: PrimaryButton(
                text: ref.text(AppTextKey.next_button),
                onPressed: selectedLanguage.value != null
                    ? () => onNext(selectedLanguage.value!)
                    : null,
                icon: Icons.arrow_forward_rounded,
              ),
          ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
