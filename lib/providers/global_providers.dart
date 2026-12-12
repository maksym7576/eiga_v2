

import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/data/DTOs/language_dto.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/services/app_config_service.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final currentLanguageProvider = Provider<LanguageDTO>((ref) {
  final configService = ref.watch(appConfigServiceProvider);
  final languageService = ref.watch(languageServiceProvider);

  return languageService.getLanguageByCode(configService.appLanguage);
});

extension TranslationX on WidgetRef {
  String text(AppTextKey textKey) {
    final currentLang = watch(currentLanguageProvider);
    final languageService = watch(languageServiceProvider);
    return languageService.getLocazication(currentLang.code, textKey.key);
  }
}