import 'package:flutter/material.dart';
import 'product_card_skeleton.dart';

class ProductGridSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductGridSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid.count(
        crossAxisCount: 2,
        childAspectRatio: 0.48,

        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: List.generate(itemCount, (index) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 100 + (index * 50)),
            curve: Curves.easeOut,
            child: const ProductCardSkeleton(),
          );
        }),
      ),
    );
  }
}
