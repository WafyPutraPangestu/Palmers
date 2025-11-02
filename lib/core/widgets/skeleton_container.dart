import 'package:flutter/material.dart';

class SkeletonContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final EdgeInsets? margin;
  final Color? color;

  const SkeletonContainer({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.margin,
    this.color,
  });

  const SkeletonContainer.circular({
    super.key,
    required double size,
    this.margin,
    this.color,
  }) : width = size,
       height = size,
       borderRadius = null;

  SkeletonContainer.rounded({
    super.key,
    this.width,
    this.height,
    double radius = 8.0,
    this.margin,
    this.color,
  }) : borderRadius = BorderRadius.all(Radius.circular(radius));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor =
        color ?? (isDark ? Colors.grey[800]! : Colors.grey[300]!);

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius:
            borderRadius ??
            (width == height
                ? BorderRadius.circular(width! / 2)
                : BorderRadius.circular(8)),
      ),
    );
  }
}
