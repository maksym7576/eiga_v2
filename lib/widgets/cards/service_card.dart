import 'package:eiga_v2/app/app_timings.dart';
import 'package:eiga_v2/app/theme/colors.dart';
import 'package:flutter/material.dart';

enum ServiceTagStyle { neutral, accent }

class ServiceCard extends StatefulWidget {
  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
    this.tagStyle = ServiceTagStyle.neutral,
    this.isSelected = false,
    this.hasToken = false,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final String tag;
  final ServiceTagStyle tagStyle;
  final bool isSelected;
  final bool hasToken;
  final VoidCallback? onTap;

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = widget.isSelected;

    final hoverSurface = const Color.fromRGBO(24, 18, 55, 0.85);
    final scaleFactor = _pressed ? 0.98 : 1.0;

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppTimings.cardSelect,
          curve: AppTimings.snappyCurve,
          transform: Matrix4.translationValues(
            0.0,
            _pressed ? -1.0 : (_hover ? -3.0 : 0.0),
            0.0,
          )..scaleByDouble(scaleFactor, scaleFactor, 1.0, 1.0),
          transformAlignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      colors.auroraBlobPurple.withValues(alpha: 0.85),
                      colors.auroraBlobIndigo.withValues(alpha: 0.85),
                    ],
                  )
                : null,
            color: isSelected ? null : (_hover ? hoverSurface : colors.surfaceGlass),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? colors.logoShadow
                  : (_hover
                      ? Colors.white.withValues(alpha: 0.35)
                      : colors.borderStrong),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? colors.auroraBlobPurple.withValues(alpha: 0.45)
                    : (_hover
                        ? Colors.black.withValues(alpha: 0.35)
                        : Colors.black.withValues(alpha: 0.2)),
                blurRadius: isSelected ? 24 : (_hover ? 20 : 12),
                offset: Offset(0, isSelected ? 8 : (_hover ? 6 : 4)),
              ),
            ],
          ),
          child: Row(
            children: [
              _IconBox(
                isSelected: isSelected,
                hover: _hover,
                child: widget.icon,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: isSelected ? 0.80 : 0.65),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _TagPill(
                      text: widget.tag,
                      style: widget.tagStyle,
                      isSelected: isSelected,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.35),
                    width: 2,
                  ),
                  color: isSelected ? Colors.white : Colors.transparent,
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.auroraBlobPurple,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.isSelected,
    required this.hover,
    required this.child,
  });

  final bool isSelected;
  final bool hover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedScale(
      scale: hover ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.auroraBlobBlue,
                    colors.auroraBlobPurple,
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.10),
          border: isSelected
              ? Border.all(color: Colors.white.withValues(alpha: 0.4))
              : Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: child,
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.text,
    required this.style,
    required this.isSelected,
  });

  final String text;
  final ServiceTagStyle style;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isAccent = style == ServiceTagStyle.accent;

    final Color bg = isSelected
        ? Colors.white.withValues(alpha: 0.25)
        : (isAccent
            ? const Color(0xFF67E8F9).withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.12));

    final Color border = isSelected
        ? Colors.white.withValues(alpha: 0.4)
        : (isAccent
            ? const Color(0xFF67E8F9).withValues(alpha: 0.4)
            : Colors.white.withValues(alpha: 0.20));

    final Color fg = isSelected
        ? Colors.white
        : (isAccent ? const Color(0xFF67E8F9) : Colors.white.withValues(alpha: 0.9));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
