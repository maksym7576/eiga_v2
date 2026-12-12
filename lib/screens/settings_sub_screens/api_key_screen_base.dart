import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/core/models/guide_step.dart';
import 'package:eiga_v2/data/DTOs/api_token_dto.dart';
import 'package:eiga_v2/data/seeds/api_token_seed.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/widgets/app_bar/app_back_bar.dart';
import 'package:eiga_v2/widgets/backgrounds/aurora_background.dart';
import 'package:eiga_v2/widgets/buttons/primary_button.dart';
import 'package:eiga_v2/widgets/guide_panel.dart';
import 'package:eiga_v2/widgets/icons/gemini_icon.dart';
import 'package:eiga_v2/widgets/icons/jimaku_icon.dart';
import 'package:eiga_v2/widgets/inputs/api_key_input_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ApiKeyScreenBase extends ConsumerStatefulWidget {
  const ApiKeyScreenBase({
    super.key,
    required this.tokenId,
  });

  final String tokenId;

  @override
  ConsumerState<ApiKeyScreenBase> createState() => _ApiKeyScreenBaseState();
}

class _ApiKeyScreenBaseState extends ConsumerState<ApiKeyScreenBase> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _initialized = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      setState(() => _controller.text = data!.text!.trim());
    }
  }

  Future<void> _save(ApiTokenDto tokenDto) async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;
    await ref.read(apiTokenServiceProvider).setToken(tokenDto, key);
    ref.invalidate(hasTokenProvider(tokenDto.id));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete(ApiTokenDto tokenDto) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1440),
        title: const Text('Remove API Key?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will disable AI translation features until a new key is added.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(apiTokenServiceProvider).deleteToken(tokenDto);
      ref.invalidate(hasTokenProvider(tokenDto.id));
      if (mounted) setState(() => _controller.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokenDto = ApiTokenSeed.tokens.firstWhere(
      (t) => t.id.toLowerCase() == widget.tokenId.toLowerCase(),
      orElse: () => ApiTokenSeed.tokens.first,
    );

    final isGemini = tokenDto.id == 'gemini';
    final title = ref.text(isGemini ? AppTextKey.gemini_api_key_title : AppTextKey.jimaku_key_title);
    final description = ref.text(isGemini ? AppTextKey.gemini_api_key_desc : AppTextKey.jimaku_key_desc);
    final badge = ref.text(isGemini ? AppTextKey.required_tag : AppTextKey.recommended_tag);
    final hint = isGemini ? 'AIzaSy...' : 'jmk_live_...';
    final freeNote = ref.text(isGemini ? AppTextKey.gemini_free_note : AppTextKey.jimaku_free_note);
    final accent = isGemini ? const Color(0xFF818CF8) : Colors.cyanAccent;
    final icon = isGemini
        ? const GeminiIcon(size: 30, color: Colors.white)
        : const JimakuIcon(size: 30, color: Colors.cyanAccent);

    final steps = isGemini
        ? [
            GuideStep(
              title: ref.text(AppTextKey.gemini_step_1_title),
              link: 'https://ai.google.dev/aistudio',
              linkLabel: ref.text(AppTextKey.gemini_step_1_link),
            ),
            GuideStep(
              title: ref.text(AppTextKey.gemini_step_2_title),
              subtitle: ref.text(AppTextKey.gemini_step_2_sub),
            ),
            GuideStep(
              title: ref.text(AppTextKey.gemini_step_3_title),
            ),
            GuideStep(
              title: ref.text(AppTextKey.gemini_step_4_title),
              subtitle: ref.text(AppTextKey.gemini_step_4_sub),
            ),
          ]
        : [
            GuideStep(
              title: ref.text(AppTextKey.jimaku_step_1_title),
              link: 'https://jimaku.cc/login',
              linkLabel: ref.text(AppTextKey.jimaku_step_1_link),
            ),
            GuideStep(
              title: ref.text(AppTextKey.jimaku_step_2_title),
              subtitle: ref.text(AppTextKey.jimaku_step_2_sub),
            ),
            GuideStep(
              title: ref.text(AppTextKey.jimaku_step_3_title),
              subtitle: ref.text(AppTextKey.jimaku_step_3_sub),
            ),
            GuideStep(
              title: ref.text(AppTextKey.jimaku_step_4_title),
              subtitle: ref.text(AppTextKey.jimaku_step_4_sub),
            ),
          ];

    final tokenService = ref.watch(apiTokenServiceProvider);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuroraBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: FutureBuilder<String>(
                  future: tokenService.getToken(tokenDto),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.cyanAccent),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)),
                      );
                    }
                    final token = snapshot.data ?? '';
                    if (!_initialized) {
                      _initialized = true;
                      _controller.text = token;
                    }
                    return _buildContent(
                      tokenDto: tokenDto,
                      title: title,
                      description: description,
                      badge: badge,
                      hint: hint,
                      freeNote: freeNote,
                      accent: accent,
                      icon: icon,
                      steps: steps,
                      hasSavedToken: token.isNotEmpty,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent({
    required ApiTokenDto tokenDto,
    required String title,
    required String description,
    required String badge,
    required String hint,
    required String freeNote,
    required Color accent,
    required Widget icon,
    required List<GuideStep> steps,
    required bool hasSavedToken,
  }) {
    return Column(
      children: [
        const AppBarBack(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(
              children: [
                _buildHeader(title: title, description: description, badge: badge, icon: icon, isMain: tokenDto.id == 'gemini'),
                const SizedBox(height: 28),
                ApiKeyInputCard(
                  controller: _controller,
                  hint: hint,
                  accent: accent,
                  obscureText: _obscure,
                  onToggleObscure: () => setState(() => _obscure = !_obscure),
                  onPaste: _paste,
                  onRemove: hasSavedToken ? () => _delete(tokenDto) : null,
                  hasSavedToken: hasSavedToken,
                ),
                const SizedBox(height: 16),
                GuidePanel(
                  steps: steps,
                  freeNote: freeNote,
                  accent: accent,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final canSave = value.text.trim().isNotEmpty;
              return Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      text: ref.text(AppTextKey.cancel),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      text: ref.text(AppTextKey.create),
                      onPressed: canSave ? () => _save(tokenDto) : null,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({
    required String title,
    required String description,
    required String badge,
    required Widget icon,
    required bool isMain,
  }) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isMain ? const Color(0xFF7C3AED) : Colors.white.withValues(alpha: 0.10),
            border: isMain
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: (isMain ? const Color(0xFF6366F1) : const Color(0xFF0EA5E9))
                    .withValues(alpha: 0.40),
                blurRadius: 30,
                offset: const Offset(0, 10),
                spreadRadius: -6,
              ),
            ],
          ),
          child: icon,
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.65),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isMain
                ? Colors.white.withValues(alpha: 0.15)
                : Colors.cyanAccent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isMain
                  ? Colors.white.withValues(alpha: 0.20)
                  : Colors.cyanAccent.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isMain ? Colors.white : Colors.cyanAccent,
            ),
          ),
        ),
      ],
    );
  }
}
