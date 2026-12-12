import 'package:eiga_v2/core/search/search_models.dart';
import 'package:eiga_v2/core/search/search_source.dart';
import 'package:eiga_v2/data/DTOs/language_dto.dart';
import 'package:eiga_v2/services/language_service.dart';

class LanguageLocalizationSearchSource extends SearchSource<LanguageDTO> {
  final LanguageService languageService;
  LanguageLocalizationSearchSource(this.languageService)
  : super(
    fetch: (query) async {
      final allLanguages = languageService.getLanguagesByLocalization();
      final text = query.text.trim().toLowerCase();

      final filtered = allLanguages.where((l) {
        if (text.isEmpty) return true;
        return l.name.toLowerCase().contains(text) ||
        l.subtitle.toLowerCase().contains(text)||
        l.code.toLowerCase().contains(text);
      }).toList();

      filtered.sort((a, b) => a.name.compareTo(b.name));

      return SearchPage(filtered, hasMore: false);
    },
    idOf: (item) => item.code,
    minQueryLength: 0,
    searchOnEmpty: true,
    debounce: const Duration(milliseconds: 150),
  );
}