import 'package:eiga_v2/widgets/app_bar/app_bar_main.dart';
import 'package:eiga_v2/widgets/backgrounds/aurora_background.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppBarMain(),
      body: Stack(
        fit: StackFit.expand,
        children: const [
          AuroraBackground(),
          Center(
            child: Text(
              'Home Screen',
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
