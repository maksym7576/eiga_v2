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
