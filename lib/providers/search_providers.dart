

import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/services/search_sources/language_search_source.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final languageSearchSourceProvider = Provider<LanguageLocalizationSearchSource>((ref) {
  final languageService = ref.watch(languageServiceProvider);

  return LanguageLocalizationSearchSource(languageService);
});