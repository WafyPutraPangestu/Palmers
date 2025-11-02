import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class CategoryListItemSkeleton extends StatelessWidget {
  const CategoryListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Card(
          elevation: 1,
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const SkeletonContainer.circular(size: 56),
            title: const SkeletonContainer(width: double.infinity, height: 16),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                SkeletonContainer(
                  width: MediaQuery.of(context).size.width * 0.4,
                  height: 12,
                ),
                const SizedBox(height: 4),
                SkeletonContainer(
                  width: MediaQuery.of(context).size.width * 0.3,
                  height: 10,
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SkeletonContainer(
                  width: 60,
                  height: 20,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 4),
                const SkeletonContainer(width: 40, height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
