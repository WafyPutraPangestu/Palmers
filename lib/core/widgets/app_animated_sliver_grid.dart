import 'package:flutter/material.dart';

class AppAnimatedSliverGrid<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(T item, int index) itemBuilder;
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final Widget Function()? skeletonBuilder;
  final int skeletonCount;

  const AppAnimatedSliverGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.65,
    this.padding,
    this.isLoading = false,
    this.skeletonBuilder,
    this.skeletonCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding ?? const EdgeInsets.all(16),
      sliver: SliverGrid.count(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        children: List.generate(
          items.length + (isLoading ? skeletonCount : 0),
          (index) {
            if (index >= items.length) {
              return skeletonBuilder?.call() ?? const SizedBox.shrink();
            }
            final item = items[index];
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 50)),
              curve: Curves.easeOutBack,
              child: itemBuilder(item, index),
            );
          },
        ),
      ),
    );
  }
}
