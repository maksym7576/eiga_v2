import '../data/repositories/api_token_repository.dart';
import '../data/DTOs/api_token_dto.dart';

class ApiTokenService {
  ApiTokenService(this.repository);

  final ApiTokenRepository repository;

  List<ApiTokenDto> getAllTokens() => repository.getAllTokens();

  ApiTokenDto? getTokenById(String id) => repository.getTokenById(id);

  Future<String> getToken(ApiTokenDto tokenDto) => repository.getToken(tokenDto);

  Future<void> setToken(ApiTokenDto tokenDto, String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return;
    await repository.setToken(tokenDto, trimmed);
  }

  Future<void> deleteToken(ApiTokenDto tokenDto) => repository.deleteToken(tokenDto);
}
