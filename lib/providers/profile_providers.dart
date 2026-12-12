import 'package:hooks_riverpod/hooks_riverpod.dart';

enum LangSlot { original, translation }

class ProfileDraft {
  const ProfileDraft({
    this.originalCode = '',
    this.translationCode = '',
    this.processingEngineId = '',
  });

  final String originalCode;
  final String translationCode;
  final String processingEngineId;

  bool get isValid =>
      originalCode.isNotEmpty &&
      translationCode.isNotEmpty &&
      originalCode.toLowerCase() != translationCode.toLowerCase();

  bool get isComplete => isValid && processingEngineId.isNotEmpty;

  ProfileDraft copyWith({
    String? originalCode,
    String? translationCode,
    String? processingEngineId,
  }) {
    return ProfileDraft(
      originalCode: originalCode ?? this.originalCode,
      translationCode: translationCode ?? this.translationCode,
      processingEngineId: processingEngineId ?? this.processingEngineId,
    );
  }
}

class ProfileDraftNotifier extends Notifier<ProfileDraft> {
  @override
  ProfileDraft build() => const ProfileDraft();

  void select(LangSlot slot, String code, {bool canSwap = true}) {
    final normalized = code.toLowerCase();

    if (slot == LangSlot.original) {
      if (state.translationCode.toLowerCase() == normalized) {
        state = state.copyWith(
          originalCode: code,
          translationCode: canSwap ? state.originalCode : '',
        );
      } else {
        state = state.copyWith(originalCode: code);
      }
    } else {
      if (state.originalCode.toLowerCase() == normalized) {
        state = state.copyWith(
          translationCode: code,
          originalCode: canSwap ? state.translationCode : '',
        );
      } else {
        state = state.copyWith(translationCode: code);
      }
    }
  }

  void selectEngine(String engineId) {
    state = state.copyWith(processingEngineId: engineId);
  }

  void swap() {
    state = state.copyWith(
      originalCode: state.translationCode,
      translationCode: state.originalCode,
    );
  }

  void reset() {
    state = const ProfileDraft();
  }
}

final profileDraftProvider =
    NotifierProvider<ProfileDraftNotifier, ProfileDraft>(ProfileDraftNotifier.new);

class LanguageProfile {
  const LanguageProfile({
    required this.id,
    required this.originalCode,
    required this.translationCode,
    required this.processingEngineId,
    this.isActive = false,
    this.lastOpenedAt,
  });

  final String id;
  final String originalCode;
  final String translationCode;
  final String processingEngineId;
  final bool isActive;
  final DateTime? lastOpenedAt;

  String get label => '${originalCode.toUpperCase()} → ${translationCode.toUpperCase()}';

  LanguageProfile copyWith({
    String? id,
    String? originalCode,
    String? translationCode,
    String? processingEngineId,
    bool? isActive,
    DateTime? lastOpenedAt,
  }) {
    return LanguageProfile(
      id: id ?? this.id,
      originalCode: originalCode ?? this.originalCode,
      translationCode: translationCode ?? this.translationCode,
      processingEngineId: processingEngineId ?? this.processingEngineId,
      isActive: isActive ?? this.isActive,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    );
  }
}

class LanguageProfilesNotifier extends Notifier<List<LanguageProfile>> {
  @override
  List<LanguageProfile> build() {
    return const [
      LanguageProfile(
        id: 'default_ja_uk',
        originalCode: 'ja',
        translationCode: 'uk',
        processingEngineId: 'gemini',
        isActive: true,
      ),
    ];
  }

  void activateProfile(String id) {
    state = [
      for (final profile in state)
        profile.copyWith(
          isActive: profile.id == id,
          lastOpenedAt: profile.id == id ? DateTime.now() : profile.lastOpenedAt,
        ),
    ];
  }

  void addProfile(LanguageProfile profile) {
    final updated = [
      for (final p in state) p.copyWith(isActive: false),
      profile.copyWith(isActive: true, lastOpenedAt: DateTime.now()),
    ];
    state = updated;
  }

  void deleteProfile(String id) {
    final remaining = state.where((p) => p.id != id).toList();
    if (remaining.isNotEmpty && !remaining.any((p) => p.isActive)) {
      remaining[0] = remaining[0].copyWith(isActive: true);
    }
    state = remaining;
  }
}

final languageProfilesProvider =
    NotifierProvider<LanguageProfilesNotifier, List<LanguageProfile>>(
  LanguageProfilesNotifier.new,
);

final activeProfileProvider = Provider<LanguageProfile?>((ref) {
  final profiles = ref.watch(languageProfilesProvider);
  for (final p in profiles) {
    if (p.isActive) return p;
  }
  return profiles.isNotEmpty ? profiles.first : null;
});
