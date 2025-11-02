// lib/features/admin/presentation/widgets/admin_category_list_skeleton.dart
import 'package:flutter/material.dart';
import 'package:palmers/core/widgets/shimmer_widget.dart';
import 'package:palmers/core/widgets/skeleton_container.dart';

class AdminCategoryListSkeleton extends StatelessWidget {
  const AdminCategoryListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => const _AdminCategoryListItemSkeleton(),
        childCount: 8,
      ),
    );
  }
}

class _AdminCategoryListItemSkeleton extends StatelessWidget {
  const _AdminCategoryListItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            SkeletonContainer.rounded(width: 56, height: 56, radius: 8),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonContainer(width: double.infinity, height: 20),
                  SizedBox(height: 8),
                  SkeletonContainer(width: 100, height: 14),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                const SkeletonContainer.circular(size: 22),
                const SizedBox(width: 16),
                const SkeletonContainer.circular(size: 22),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
