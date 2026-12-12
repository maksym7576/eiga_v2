import 'package:eiga_v2/providers/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'service_card.dart';

class JimakuCard extends ConsumerWidget {
  const JimakuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tag,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasTokenAsync = ref.watch(hasTokenProvider('jimaku'));
    final hasToken = hasTokenAsync.asData?.value ?? false;

    return ServiceCard(
      hasToken: hasToken,
      title: title,
      subtitle: subtitle,
      tag: tag,
      tagStyle: ServiceTagStyle.accent,
      icon: const SizedBox(
        width: 24,
        height: 24,
        child: CustomPaint(painter: _SubtitlePainter(color: Color(0xFF67E8F9))),
      ),
      onTap: onTap,
    );
  }
}

class _SubtitlePainter extends CustomPainter {
  const _SubtitlePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3 * k, 5 * k, 18 * k, 14 * k),
        Radius.circular(3 * k),
      ),
      paint,
    );

    final lines = Path()
      ..moveTo(7 * k, 11 * k)
      ..lineTo(11 * k, 11 * k)
      ..moveTo(13 * k, 11 * k)
      ..lineTo(17 * k, 11 * k)
      ..moveTo(7 * k, 15 * k)
      ..lineTo(14 * k, 15 * k);
    canvas.drawPath(lines, paint);
  }

  @override
  bool shouldRepaint(_SubtitlePainter old) => old.color != color;
}
