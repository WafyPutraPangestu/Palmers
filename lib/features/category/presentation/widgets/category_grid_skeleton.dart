import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';
import 'category_card_skeleton.dart';

class CategoryGridSkeleton extends StatelessWidget {
  final int itemCount;

  const CategoryGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),

      sliver: SliverGrid.count(
        crossAxisCount: context.isSmallScreen ? 2 : 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,

        childAspectRatio: 0.75,
        children: List.generate(itemCount, (index) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 100 + (index * 50)),
            curve: Curves.easeOut,
            child: const CategoryCardSkeleton(),
          );
        }),
      ),
    );
  }
}
