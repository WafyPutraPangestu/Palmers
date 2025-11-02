import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:shimmer/shimmer.dart';

class CategoryFormLoading extends StatelessWidget {
  const CategoryFormLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildImageSectionShimmer(context),
          const SizedBox(height: 24),
          _buildFormFieldsShimmer(context),
          const SizedBox(height: 32),
          _buildButtonShimmer(context),
        ],
      ),
    );
  }

  Widget _buildImageSectionShimmer(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Shimmer.fromColors(
              baseColor: context.colorScheme.surfaceVariant,
              highlightColor: context.colorScheme.surface,
              child: Container(
                height: 20,
                width: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Shimmer.fromColors(
              baseColor: context.colorScheme.surfaceVariant,
              highlightColor: context.colorScheme.surface,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Shimmer.fromColors(
                    baseColor: context.colorScheme.surfaceVariant,
                    highlightColor: context.colorScheme.surface,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Shimmer.fromColors(
                    baseColor: context.colorScheme.surfaceVariant,
                    highlightColor: context.colorScheme.surface,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormFieldsShimmer(BuildContext context) {
    return Column(
      children: [
        _buildTextFieldShimmer(context),
        const SizedBox(height: 16),
        _buildTextFieldShimmer(context),
      ],
    );
  }

  Widget _buildTextFieldShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colorScheme.surfaceVariant,
      highlightColor: context.colorScheme.surface,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildButtonShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colorScheme.surfaceVariant,
      highlightColor: context.colorScheme.surface,
      child: Container(
        height: 48,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
