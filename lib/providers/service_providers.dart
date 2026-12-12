import 'package:eiga_v2/data/repositories/api_token_repository.dart';
import 'package:eiga_v2/services/api_token_service.dart';
import 'package:eiga_v2/services/app_config_service.dart';
import 'package:eiga_v2/services/app_storage_service.dart';
import 'package:eiga_v2/services/language_service.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final appStorageServiceProvider = Provider<AppStorageService>((ref) {
  throw UnimplementedError('Fail to initialize app storage service');
});

final appConfigServiceProvider = Provider<AppConfigService>((ref) {
  final storage = ref.watch(appStorageServiceProvider);
  return AppConfigService(storage);
});

final languageServiceProvider = Provider<LanguageService>((ref) {
  return LanguageService();
});

final apiTokenRepositoryProvider = Provider<ApiTokenRepository>((ref) {
  return ApiTokenRepository();
});

final apiTokenServiceProvider = Provider<ApiTokenService>((ref) {
  final repo = ref.watch(apiTokenRepositoryProvider);
  return ApiTokenService(repo);
});

final hasTokenProvider = FutureProvider.family<bool, String>((ref, tokenId) async {
  final tokenService = ref.watch(apiTokenServiceProvider);
  final tokenDto = tokenService.getTokenById(tokenId);
  if (tokenDto == null) return false;
  final token = await tokenService.getToken(tokenDto);
  return token.trim().isNotEmpty;
});
