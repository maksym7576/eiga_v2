import 'package:intl/intl.dart';

class LanguageDTO {
  const LanguageDTO({
    required this.code,
    required this.name,
    required this.subtitle,
    this.tokenizeWithAi = false,
    this.supportsSubtitleProcessing = true,
    this.supportsTranslation = true,
    this.readingOptions = const [],
    this.removeSpacing = const [],
    this.textDirection = TextDirection.LTR,
    this.localization,
  });

  final String code;
  final String name;
  final String subtitle;
  final bool tokenizeWithAi;
  final bool supportsSubtitleProcessing;
  final bool supportsTranslation;

  final List<String> readingOptions;
  final List<String> removeSpacing;

  final TextDirection textDirection;
  final Map<String, String>? localization;
}
