import 'package:flutter/material.dart';
import 'category_list_item_skeleton.dart';

class CategoryListSkeleton extends StatelessWidget {
  final int itemCount;

  const CategoryListSkeleton({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 100 + (index * 30)),
          curve: Curves.easeOut,
          child: const CategoryListItemSkeleton(),
        );
      }, childCount: itemCount),
    );
  }
}
