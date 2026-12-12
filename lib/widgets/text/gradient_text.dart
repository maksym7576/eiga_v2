import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.style,
    required this.gradient,
    this.padding = EdgeInsets.zero,
    this.maxLines,
    this.softWrap,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final Gradient gradient;
  final EdgeInsetsGeometry padding;
  final int? maxLines;
  final bool? softWrap;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: gradient.createShader,
      child: Padding(
        padding: padding,
        child: Text(
          text,
          style: style.copyWith(color: Colors.white),
          maxLines: maxLines,
          softWrap: softWrap,
          textAlign: textAlign,
        ),
      ),
    );
  }
}
