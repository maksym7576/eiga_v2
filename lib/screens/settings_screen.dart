import 'package:eiga_v2/widgets/app_bar/app_back_bar.dart';
import 'package:eiga_v2/widgets/backgrounds/aurora_background.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppBarBack(),
      body: Stack(
        fit: StackFit.expand,
        children: const [
          AuroraBackground(),
          Center(
            child: Text(
              'Settings Screen',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
