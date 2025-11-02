import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/extensions/context_extension.dart';

class AddressFormLoading extends StatelessWidget {
  const AddressFormLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Section Loading
          _buildSearchSectionLoading(context),
          const SizedBox(height: 16),

          // Form and Map Section Loading
          if (context.isTablet)
            _buildTabletLayoutLoading(context)
          else
            _buildMobileLayoutLoading(context),

          const SizedBox(height: 24),

          // Default Address Checkbox Loading
          _buildDefaultCheckboxLoading(context),
          const SizedBox(height: 24),

          // Submit Button Loading
          _buildSubmitButtonLoading(context),
        ],
      ),
    );
  }

  Widget _buildSearchSectionLoading(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Shimmer.fromColors(
              baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
              highlightColor: context.colorScheme.surface,
              child: Container(
                height: 20,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Shimmer.fromColors(
              baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
              highlightColor: context.colorScheme.surface,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: context.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayoutLoading(BuildContext context) {
    return Column(
      children: [
        _buildMapSectionLoading(context),
        const SizedBox(height: 16),
        _buildFormFieldsLoading(context),
      ],
    );
  }

  Widget _buildTabletLayoutLoading(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildFormFieldsLoading(context)),
        const SizedBox(width: 16),
        Expanded(child: _buildMapSectionLoading(context)),
      ],
    );
  }

  Widget _buildMapSectionLoading(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Map Loading
          Shimmer.fromColors(
            baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
            highlightColor: context.colorScheme.surface,
            child: Container(
              height: context.isTablet ? 400 : 250,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: const Center(
                child: Icon(Icons.map, size: 48, color: Colors.grey),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Coordinates Loading
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildCoordinateFieldLoading(context)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCoordinateFieldLoading(context)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateFieldLoading(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: context.colorScheme.surfaceVariant.withOpacity(0.5),
            highlightColor: context.colorScheme.surface,
            child: Container(
              height: 12,
              width: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Shimmer.fromColors(
            baseColor: context.colorScheme.surfaceVariant.withOpacity(0.5),
            highlightColor: context.colorScheme.surface,
            child: Container(
              height: 16,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFieldsLoading(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextFieldLoading(context),
            const SizedBox(height: 16),
            _buildTextFieldLoading(context, height: 80),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextFieldLoading(context)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextFieldLoading(context)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextFieldLoading(context)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextFieldLoading(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFieldLoading(BuildContext context, {double height = 56}) {
    return Shimmer.fromColors(
      baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
      highlightColor: context.colorScheme.surface,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: context.colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultCheckboxLoading(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Shimmer.fromColors(
              baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
              highlightColor: context.colorScheme.surface,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Shimmer.fromColors(
                    baseColor: context.colorScheme.surfaceVariant.withOpacity(
                      0.3,
                    ),
                    highlightColor: context.colorScheme.surface,
                    child: Container(
                      height: 16,
                      width: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Shimmer.fromColors(
                    baseColor: context.colorScheme.surfaceVariant.withOpacity(
                      0.3,
                    ),
                    highlightColor: context.colorScheme.surface,
                    child: Container(
                      height: 12,
                      width: 250,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButtonLoading(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colorScheme.surfaceVariant.withOpacity(0.3),
      highlightColor: context.colorScheme.surface,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
