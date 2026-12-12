import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../DTOs/api_token_dto.dart';
import '../seeds/api_token_seed.dart';

class ApiTokenRepository {
  static const _storage = FlutterSecureStorage();

  List<ApiTokenDto> getAllTokens() {
    return ApiTokenSeed.tokens;
  }

  ApiTokenDto? getTokenById(String id) {
    try {
      return ApiTokenSeed.tokens.firstWhere(
        (t) => t.id.toLowerCase() == id.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> getToken(ApiTokenDto tokenDto) async {
    final token = await _storage.read(key: tokenDto.storageKey);
    return token ?? '';
  }

  Future<void> setToken(ApiTokenDto tokenDto, String apiKey) async {
    await _storage.write(key: tokenDto.storageKey, value: apiKey);
  }

  Future<void> deleteToken(ApiTokenDto tokenDto) async {
    await _storage.delete(key: tokenDto.storageKey);
  }
}
