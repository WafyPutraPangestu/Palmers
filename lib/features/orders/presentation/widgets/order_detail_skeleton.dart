import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';

class OrderDetailSkeleton extends StatelessWidget {
  const OrderDetailSkeleton({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSkeletonCard(context, height: 80),
          const SizedBox(height: 16),
          _buildSkeletonCard(context, height: 60),
          const SizedBox(height: 16),
          _buildSkeletonCard(context, height: 200),
          const SizedBox(height: 16),
          _buildSkeletonCard(context, height: 100),
          const SizedBox(height: 16),
          _buildSkeletonCard(context, height: 120),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context, {required double height}) {
    return Card(
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
            ],
          ),
        ),
      ),
    );
  }
}
