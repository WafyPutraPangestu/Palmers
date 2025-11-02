import 'package:flutter/material.dart';

class AppAnimatedSliverList<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(T item, int index) itemBuilder;
  final bool isLoading;
  final Widget Function()? skeletonBuilder;
  final int skeletonCount;

  const AppAnimatedSliverList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.isLoading = false,
    this.skeletonBuilder,
    this.skeletonCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index >= items.length) {
          return skeletonBuilder?.call() ?? const SizedBox.shrink();
        }
        final item = items[index];
        return AnimatedContainer(
          duration: Duration(milliseconds: 200 + (index * 30)),
          curve: Curves.easeOut,
          child: itemBuilder(item, index),
        );
      }, childCount: items.length + (isLoading ? skeletonCount : 0)),
    );
  }
}
