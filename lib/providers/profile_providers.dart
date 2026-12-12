import 'dart:convert';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/services/app_storage_service.dart';
import 'package:eiga_v2/services/database/database_service.dart';
import 'package:flutter/foundation.dart';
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
          originalCode: canSwap ? state.originalCode : '',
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'originalCode': originalCode,
        'translationCode': translationCode,
        'processingEngineId': processingEngineId,
        'isActive': isActive,
        'lastOpenedAt': lastOpenedAt?.toIso8601String(),
      };

  factory LanguageProfile.fromJson(Map<String, dynamic> json) => LanguageProfile(
        id: json['id'] as String,
        originalCode: json['originalCode'] as String,
        translationCode: json['translationCode'] as String,
        processingEngineId: json['processingEngineId'] as String? ?? 'gemini',
        isActive: json['isActive'] as bool? ?? false,
        lastOpenedAt: json['lastOpenedAt'] != null
            ? DateTime.tryParse(json['lastOpenedAt'] as String)
            : null,
      );
}

class LanguageProfilesNotifier extends Notifier<List<LanguageProfile>> {
  static const String _storageKey = 'saved_language_profiles';

  AppStorageService get _storage => ref.read(appStorageServiceProvider);

  @override
  List<LanguageProfile> build() {
    try {
      final list = _storage.getStringList(_storageKey);
      if (list != null && list.isNotEmpty) {
        return list
            .map((e) => LanguageProfile.fromJson(jsonDecode(e) as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}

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

  void _save(List<LanguageProfile> profiles) {
    state = profiles;
    try {
      final list = profiles.map((p) => jsonEncode(p.toJson())).toList();
      _storage.setStringList(_storageKey, list);
    } catch (_) {}
  }

  void activateProfile(String id) {
    final updated = [
      for (final profile in state)
        profile.copyWith(
          isActive: profile.id == id,
          lastOpenedAt: profile.id == id ? DateTime.now() : profile.lastOpenedAt,
        ),
    ];
    _save(updated);
  }

  void addProfile(LanguageProfile profile) {
    final updated = [
      for (final p in state) p.copyWith(isActive: false),
      profile.copyWith(isActive: true, lastOpenedAt: DateTime.now()),
    ];
    _save(updated);
  }

  Future<void> createProfile({
    required String originalCode,
    required String translationCode,
    String processingEngineId = 'gemini',
  }) async {
    final newId = 'profile_${originalCode}_${translationCode}_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await DatabaseService.openIsarDatabase(dbName: newId);
    } catch (e) {
      debugPrint('Failed to create Isar database for profile $newId: $e');
    }

    final newProfile = LanguageProfile(
      id: newId,
      originalCode: originalCode,
      translationCode: translationCode,
      processingEngineId: processingEngineId,
      isActive: true,
      lastOpenedAt: DateTime.now(),
    );
    addProfile(newProfile);
  }

  void deleteProfile(String id) {
    var remaining = state.where((p) => p.id != id).toList();
    if (remaining.isNotEmpty && !remaining.any((p) => p.isActive)) {
      remaining[0] = remaining[0].copyWith(isActive: true);
    }
    _save(remaining);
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
