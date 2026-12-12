import 'package:eiga_v2/app/localization/app_text_key.dart';
import 'package:eiga_v2/providers/global_providers.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/screens/settings_sub_screens/gemini_key_screen.dart';
import 'package:eiga_v2/screens/settings_sub_screens/jimaku_key_screen.dart';
import 'package:eiga_v2/services/app_config_service.dart';
import 'package:eiga_v2/widgets/app_bar/app_back_bar.dart';
import 'package:eiga_v2/widgets/backgrounds/aurora_background.dart';
import 'package:eiga_v2/widgets/cards/gemini_card.dart';
import 'package:eiga_v2/widgets/cards/jimaku_card.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appConfigService = ref.watch(appConfigServiceProvider);
    final currentLang = appConfigService.appLanguage;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppBarBack(),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuroraBackground(),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'API Keys',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.6),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GeminiCard(
                        title: ref.text(AppTextKey.gemini_title),
                        subtitle: ref.text(AppTextKey.gemini_desc),
                        tag: ref.text(AppTextKey.required_tag),
                        onTap: () {
                          Navigator.push(context, GeminiKeyScreen.route());
                        },
                      ),
                      const SizedBox(height: 12),
                      JimakuCard(
                        title: ref.text(AppTextKey.jumaku_title),
                        subtitle: ref.text(AppTextKey.jumaku_desc),
                        tag: ref.text(AppTextKey.recommended_tag),
                        onTap: () {
                          Navigator.push(context, JimakuKeyScreen.route());
                        },
                      ),
                      const SizedBox(height: 24),
                      Divider(color: Colors.white.withValues(alpha: 0.12)),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.language, color: Colors.white70),
                        title: Text(
                          ref.text(AppTextKey.app_language),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          currentLang.toUpperCase(),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                        ),
                        trailing: PopupMenuButton<String>(
                          initialValue: currentLang,
                          color: const Color(0xFF1E1440),
                          onSelected: (newLang) async {
                            appConfigService.appLanguage = newLang;
                            ref.invalidate(appConfigServiceProvider);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'en', child: Text('English', style: TextStyle(color: Colors.white))),
                            PopupMenuItem(value: 'uk', child: Text('Українська', style: TextStyle(color: Colors.white))),
                          ],
                          child: Chip(
                            backgroundColor: const Color(0xFF1E1440),
                            label: Text(
                              currentLang == 'en' ? 'English' : 'Українська',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
