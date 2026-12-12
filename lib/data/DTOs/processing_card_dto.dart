import 'package:eiga_v2/app/localization/app_text_key.dart';

class ProcessingCardDTO {
  const ProcessingCardDTO({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.designVariant,
    required this.tagKey,
    this.isDefault = false,
  });

  final String id;
  final AppTextKey titleKey;
  final AppTextKey descriptionKey;
  final String designVariant;
  final AppTextKey tagKey;
  final bool isDefault;

  static const defaultGeminiCard = ProcessingCardDTO(
    id: 'gemini',
    titleKey: AppTextKey.gemini_title,
    descriptionKey: AppTextKey.gemini_desc,
    designVariant: 'gemini',
    tagKey: AppTextKey.required_tag,
    isDefault: true,
  );

  static const japaneseCards = [
    ProcessingCardDTO(
      id: 'gemini',
      titleKey: AppTextKey.gemini_title,
      descriptionKey: AppTextKey.gemini_desc,
      designVariant: 'gemini',
      tagKey: AppTextKey.required_tag,
      isDefault: true,
    ),
    ProcessingCardDTO(
      id: 'jumaku',
      titleKey: AppTextKey.jumaku_title,
      descriptionKey: AppTextKey.jumaku_desc,
      designVariant: 'jumaku',
      tagKey: AppTextKey.recommended_tag,
      isDefault: false,
    ),
  ];
}
