import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.style,
    required dynamic gradient,
    this.padding = EdgeInsets.zero,
    this.maxLines,
    this.softWrap,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final EdgeInsetsGeometry padding;
  final int? maxLines;
  final bool? softWrap;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: style.copyWith(color: Colors.cyanAccent),
        maxLines: maxLines,
        softWrap: softWrap,
        textAlign: textAlign,
      ),
    );
  }
}
