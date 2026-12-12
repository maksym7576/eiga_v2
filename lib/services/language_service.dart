import 'package:eiga_v2/data/DTOs/language_dto.dart';
import 'package:eiga_v2/data/DTOs/processing_card_dto.dart';
import 'package:eiga_v2/data/seeds/language_seed.dart';

class LanguageService {
  final List<LanguageDTO> _languages;

  LanguageService({List<LanguageDTO>? initialLanguages})
      : _languages = initialLanguages ?? List.from(LanguageSeed.languages);

  List<LanguageDTO> getAllLanguages() {
    return List.unmodifiable(_languages);
  }

  LanguageDTO getLanguageByCode(String code) {
    for (final lang in _languages) {
      if (lang.code.toLowerCase() == code.toLowerCase()) {
        return lang;
      }
    }
    return getLanguagesByLocalization().first;
  }

  String getLocazication(String langCode, String key) {
    final language = getLanguageByCode(langCode);
    final localized = language.localization?[key];
    if (localized != null) return localized;

    final enLanguage = getLanguageByCode('en');
    return enLanguage.localization?[key] ?? key;
  }

  List<LanguageDTO> getLanguagesByLocalization() {
    return _languages
        .where((lang) => lang.localization != null && lang.localization!.isNotEmpty)
        .toList();
  }

  List<LanguageDTO> getOriginalLanguages() {
    return _languages
        .where((lang) => lang.supportsSubtitleProcessing)
        .toList();
  }

  List<LanguageDTO> getTranslationLanguages() {
    return _languages
        .where((lang) => lang.supportsTranslation)
        .toList();
  }

  List<ProcessingCardDTO> getProcessingCardsForLanguage(String code) {
    if (code.toLowerCase() == 'ja') {
      return ProcessingCardDTO.japaneseCards;
    }
    return [ProcessingCardDTO.defaultGeminiCard];
  }
}
