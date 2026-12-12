import '../DTOs/api_token_dto.dart';

class ApiTokenSeed {
  static const List<ApiTokenDto> tokens = [
    ApiTokenDto(id: 'gemini', storageKey: 'gemini_api_key', name: 'Gemini'),
    ApiTokenDto(id: 'jimaku', storageKey: 'jimaku_api_key', name: 'Jimaku'),
  ];
}
