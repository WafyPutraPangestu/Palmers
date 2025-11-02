// rating_card_skeleton.dart
import 'package:flutter/material.dart';
import 'package:palmers/core/widgets/shimmer_widget.dart';
import 'package:palmers/core/widgets/skeleton_container.dart';

class RatingCardSkeleton extends StatelessWidget {
  const RatingCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with avatar and name
                Row(
                  children: [
                    const SkeletonContainer.circular(size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonContainer(
                            width: MediaQuery.of(context).size.width * 0.3,
                            height: 16,
                          ),
                          const SizedBox(height: 4),
                          SkeletonContainer(
                            width: MediaQuery.of(context).size.width * 0.2,
                            height: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Rating stars
                Row(
                  children: [
                    ...List.generate(
                      5,
                      (index) => Container(
                        margin: EdgeInsets.only(right: index < 4 ? 4 : 0),
                        child: const SkeletonContainer(width: 20, height: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SkeletonContainer(width: 40, height: 20),
                  ],
                ),
                const SizedBox(height: 12),

                // Review text
                const SkeletonContainer(width: double.infinity, height: 16),
                const SizedBox(height: 4),
                SkeletonContainer(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: 16,
                ),
                const SizedBox(height: 4),
                SkeletonContainer(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 16,
                ),
                const SizedBox(height: 12),

                // Images
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    itemBuilder: (context, index) => Container(
                      width: 80,
                      height: 80,
                      margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                      child: const SkeletonContainer(
                        width: 80,
                        height: 80,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Footer
                Row(
                  children: [
                    const SkeletonContainer(width: 60, height: 12),
                    const Spacer(),
                    const SkeletonContainer(width: 80, height: 12),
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

// rating_list_skeleton.dart
class RatingListSkeleton extends StatelessWidget {
  final int itemCount;

  const RatingListSkeleton({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 100 + (index * 50)),
          curve: Curves.easeOut,
          child: const RatingCardSkeleton(),
        );
      }, childCount: itemCount),
    );
  }
}

// rating_detail_skeleton.dart
class RatingDetailSkeleton extends StatelessWidget {
  const RatingDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const SkeletonContainer(width: 60, height: 60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonContainer(
                            width: double.infinity,
                            height: 16,
                          ),
                          const SizedBox(height: 8),
                          SkeletonContainer(
                            width: MediaQuery.of(context).size.width * 0.6,
                            height: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // User info
            Row(
              children: [
                const SkeletonContainer.circular(size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonContainer(
                        width: MediaQuery.of(context).size.width * 0.3,
                        height: 18,
                      ),
                      const SizedBox(height: 4),
                      SkeletonContainer(
                        width: MediaQuery.of(context).size.width * 0.2,
                        height: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Rating stars
            Row(
              children: [
                ...List.generate(
                  5,
                  (index) => Container(
                    margin: EdgeInsets.only(right: index < 4 ? 6 : 0),
                    child: const SkeletonContainer(width: 24, height: 24),
                  ),
                ),
                const SizedBox(width: 12),
                const SkeletonContainer(width: 50, height: 24),
              ],
            ),
            const SizedBox(height: 20),

            // Review text
            const SkeletonContainer(width: double.infinity, height: 16),
            const SizedBox(height: 8),
            const SkeletonContainer(width: double.infinity, height: 16),
            const SizedBox(height: 8),
            const SkeletonContainer(width: double.infinity, height: 16),
            const SizedBox(height: 8),
            SkeletonContainer(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 16,
            ),
            const SizedBox(height: 20),

            // Images grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: 6,
              itemBuilder: (context, index) => const SkeletonContainer(
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: SkeletonContainer(
                    width: double.infinity,
                    height: 48,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SkeletonContainer(
                    width: double.infinity,
                    height: 48,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// rating_form_skeleton.dart
class RatingFormSkeleton extends StatelessWidget {
  const RatingFormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const SkeletonContainer(width: 60, height: 60),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SkeletonContainer(
                            width: double.infinity,
                            height: 16,
                          ),
                          const SizedBox(height: 8),
                          SkeletonContainer(
                            width: MediaQuery.of(context).size.width * 0.6,
                            height: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Rating section
            const SkeletonContainer(width: 120, height: 20),
            const SizedBox(height: 12),
            Row(
              children: List.generate(
                5,
                (index) => Container(
                  margin: EdgeInsets.only(right: index < 4 ? 8 : 0),
                  child: const SkeletonContainer(width: 32, height: 32),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Review section
            const SkeletonContainer(width: 100, height: 20),
            const SizedBox(height: 12),
            SkeletonContainer(
              width: double.infinity,
              height: 120,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 24),

            // Images section
            const SkeletonContainer(width: 150, height: 20),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                itemBuilder: (context, index) => Container(
                  width: 100,
                  height: 100,
                  margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                  child: SkeletonContainer(
                    width: 100,
                    height: 100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SkeletonContainer(
              width: 150,
              height: 40,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 32),

            // Submit button
            SkeletonContainer(
              width: double.infinity,
              height: 48,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
      ),
    );
  }
}
