import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';

class OrderTrackingSkeleton extends StatelessWidget {
  const OrderTrackingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSkeletonCard(context, height: 100), // Increased height
            const SizedBox(height: 16),
            _buildSkeletonCard(context, height: 300),
            const SizedBox(height: 16),
            _buildSkeletonCard(context, height: 80), // Increased height
            const SizedBox(height: 16),
            _buildSkeletonCard(context, height: 140), // Increased height
            const SizedBox(height: 16),
            _buildSkeletonCard(context, height: 120), // Increased height
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context, {required double height}) {
    return Card(
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Added this to prevent overflow
          children: [
            Container(
              width: 150,
              height: 16,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            if (height > 100) ...[
              const SizedBox(height: 8),
              Container(
                width: 200,
                height: 12,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
            // Add flexible space to prevent overflow
            if (height > 120) ...[
              const SizedBox(height: 8),
              Flexible(
                child: Container(
                  width: 120,
                  height: 12,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
