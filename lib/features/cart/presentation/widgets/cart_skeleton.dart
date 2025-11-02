import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class CartSkeleton extends StatelessWidget {
  const CartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildSummarySkeleton(),
          ),
        ),

        SliverList.builder(
          itemCount: 5,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _buildCartItemSkeleton(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummarySkeleton() {
    return ShimmerWidget(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SkeletonContainer(width: 24, height: 24),
                  SizedBox(width: 8),
                  SkeletonContainer(width: 150, height: 20),
                ],
              ),

              SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SkeletonContainer(width: 18, height: 18),
                      SizedBox(width: 8),
                      SkeletonContainer(width: 80, height: 16),
                    ],
                  ),
                  SkeletonContainer(width: 60, height: 16),
                ],
              ),

              SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SkeletonContainer(width: 18, height: 18),
                      SizedBox(width: 8),
                      SkeletonContainer(width: 100, height: 16),
                    ],
                  ),
                  SkeletonContainer(width: 50, height: 16),
                ],
              ),

              SizedBox(height: 16),

              SkeletonContainer(width: double.infinity, height: 1),

              SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SkeletonContainer(width: 20, height: 20),
                      SizedBox(width: 8),
                      SkeletonContainer(width: 80, height: 18),
                    ],
                  ),
                  SkeletonContainer(width: 100, height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemSkeleton() {
    return ShimmerWidget(
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonContainer(width: 80, height: 80),

              SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonContainer(width: double.infinity, height: 18),
                    SizedBox(height: 4),
                    SkeletonContainer(width: 100, height: 14),
                    SizedBox(height: 8),
                    SkeletonContainer(width: 80, height: 16),
                    SizedBox(height: 8),
                    SkeletonContainer(width: 120, height: 16),
                  ],
                ),
              ),

              Column(
                children: [
                  SkeletonContainer.circular(size: 32),
                  SizedBox(height: 8),
                  SkeletonContainer(width: 40, height: 96),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
