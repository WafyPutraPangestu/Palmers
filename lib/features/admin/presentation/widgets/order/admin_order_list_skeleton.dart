import 'package:flutter/material.dart';
import '../../../../../core/widgets/shimmer_widget.dart';
import '../../../../../core/widgets/skeleton_container.dart';

class AdminOrderListSkeleton extends StatelessWidget {
  final int itemCount;

  const AdminOrderListSkeleton({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 100 + (index * 30)),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: const AdminOrderListItemSkeleton(),
        );
      }, childCount: itemCount),
    );
  }
}

class AdminOrderListItemSkeleton extends StatelessWidget {
  const AdminOrderListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: ShimmerWidget(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header section
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonContainer(width: 150, height: 20),
                          const SizedBox(height: 6),
                          SkeletonContainer(width: 120, height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SkeletonContainer.rounded(
                      width: 80,
                      height: 24,
                      radius: 12,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Info section
                Row(
                  children: [
                    SkeletonContainer(width: 100, height: 16),
                    const SizedBox(width: 16),
                    SkeletonContainer(width: 120, height: 16),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SkeletonContainer(width: 140, height: 14),
                    const Spacer(),
                    SkeletonContainer.rounded(
                      width: 60,
                      height: 20,
                      radius: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Footer section
                Row(
                  children: [
                    SkeletonContainer.rounded(width: 80, height: 32, radius: 8),
                    const Spacer(),
                    SkeletonContainer.rounded(width: 70, height: 32, radius: 8),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
