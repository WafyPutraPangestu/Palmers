import 'package:flutter/material.dart';
import '../../../../../core/widgets/shimmer_widget.dart';
import '../../../../../core/widgets/skeleton_container.dart';

class AdminProductListSkeleton extends StatelessWidget {
  final int itemCount;

  const AdminProductListSkeleton({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 100 + (index * 30)),
          curve: Curves.easeOut,

          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: AdminProductListItemSkeleton(),
        );
      }, childCount: itemCount),
    );
  }
}

class AdminProductListItemSkeleton extends StatelessWidget {
  const AdminProductListItemSkeleton({super.key});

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
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: ShimmerWidget(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonContainer.rounded(width: 80, height: 80, radius: 12),
                SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonContainer(width: double.infinity, height: 20),
                      SizedBox(height: 8),

                      SkeletonContainer.rounded(
                        width: 100,
                        height: 16,
                        radius: 12,
                      ),
                      SizedBox(height: 8),

                      SkeletonContainer(width: 120, height: 16),
                      SizedBox(height: 8),

                      Row(
                        children: [
                          SkeletonContainer(width: 60, height: 14),
                          SizedBox(width: 12),
                          SkeletonContainer(width: 40, height: 14),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),

                Column(
                  children: [
                    SkeletonContainer.rounded(width: 36, height: 36, radius: 8),
                    SizedBox(height: 8),
                    SkeletonContainer.rounded(width: 36, height: 36, radius: 8),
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
