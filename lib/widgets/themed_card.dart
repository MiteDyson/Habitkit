import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ThemedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final VoidCallback? onTap;

  const ThemedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.gradient,
    this.borderRadius,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = isDark ? AppStyle.standard : AppStyle.cartoon;
    
    final effectiveRadius = borderRadius ?? BorderRadius.circular(16);
    final effectiveColor = color ?? (isDark ? const Color(0xFF1a1a1a) : Colors.white);

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: child);
    }

    Widget card;

    switch (style) {
      case AppStyle.cartoon:
        card = Container(
          decoration: BoxDecoration(
            color: effectiveColor,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: isDark ? Colors.white : Colors.black,
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.white : Colors.black,
                offset: const Offset(2, 2),
                blurRadius: 0,
                spreadRadius: 0,
              ),
            ],
          ),
          child: content,
        );
        break;
      case AppStyle.standard:
        card = Container(
          decoration: BoxDecoration(
            color: gradient == null ? effectiveColor : null,
            gradient: gradient,
            borderRadius: effectiveRadius,
            border: border,
          ),
          child: content,
        );
        break;
    }

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
        child: card,
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
