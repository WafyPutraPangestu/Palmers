import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';

class CheckoutSkeleton extends StatelessWidget {
  const CheckoutSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        // Address Section Skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: context.defaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppShimmerBox(
                      width: 24,
                      height: 24,
                      borderRadius: context.smallBorderRadius,
                    ),
                    context.smallSpacing,
                    const AppShimmerText(width: 150, height: 20),
                  ],
                ),
                context.defaultSpacing,
                _buildAddressSkeleton(context),
              ],
            ),
          ),
        ),

        // Items Section Title Skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: context.horizontalPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppShimmerBox(
                      width: 24,
                      height: 24,
                      borderRadius: context.smallBorderRadius,
                    ),
                    context.smallSpacing,
                    const AppShimmerText(width: 120, height: 20),
                  ],
                ),
                context.defaultSpacing,
              ],
            ),
          ),
        ),

        // Items List Skeleton
        SliverList.separated(
          itemCount: 3,
          itemBuilder: (context, index) {
            return Padding(
              padding: context.horizontalPadding,
              child: _buildItemSkeleton(context),
            );
          },
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
        ),

        // Summary Section Skeleton
        SliverToBoxAdapter(
          child: Padding(
            padding: context.defaultPadding,
            child: _buildSummarySkeleton(context),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.huge + AppSpacing.xxl),
        ),
      ],
    );
  }

  Widget _buildAddressSkeleton(BuildContext context) {
    return AppShimmerWidget(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: context.largeBorderRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: context.largeBorderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.surfaceContainer.withOpacity(0.3),
                context.colorScheme.surface,
              ],
            ),
          ),
          padding: context.defaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppShimmerBox(
                        width: 28,
                        height: 28,
                        borderRadius: context.smallBorderRadius,
                      ),
                      context.smallSpacing,
                      const AppShimmerText(width: 120, height: 18),
                    ],
                  ),
                  AppShimmerBox(
                    width: 32,
                    height: 32,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ],
              ),
              context.defaultSpacing,
              Container(
                padding: context.defaultPadding,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer.withOpacity(0.5),
                  borderRadius: context.smallBorderRadius,
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmerText(width: double.infinity, height: 16),
                    SizedBox(height: 4),
                    AppShimmerText(width: 200, height: 16),
                    SizedBox(height: AppSpacing.sm),
                    AppShimmerText(width: 150, height: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemSkeleton(BuildContext context) {
    return AppShimmerWidget(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: context.defaultBorderRadius,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: context.defaultBorderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.surfaceContainer.withOpacity(0.3),
                context.colorScheme.surface,
              ],
            ),
          ),
          padding: context.defaultPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppShimmerBox(
                width: 70,
                height: 70,
                borderRadius: context.smallBorderRadius,
              ),
              context.defaultSpacing,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppShimmerText(width: double.infinity, height: 16),
                    context.smallSpacing,
                    AppShimmerBox(
                      width: 80,
                      height: 18,
                      borderRadius: context.smallBorderRadius,
                    ),
                    context.smallSpacing,
                    const AppShimmerText(width: 100, height: 16),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppShimmerBox(
                    width: 40,
                    height: 20,
                    borderRadius: context.smallBorderRadius,
                  ),
                  context.smallSpacing,
                  AppShimmerBox(
                    width: 60,
                    height: 20,
                    borderRadius: context.smallBorderRadius,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySkeleton(BuildContext context) {
    return AppShimmerWidget(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: context.largeBorderRadius),
        child: Column(
          children: [
            // Header
            Container(
              padding: context.defaultPadding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(context.largeBorderRadius.topLeft.x),
                  topRight: Radius.circular(
                    context.largeBorderRadius.topRight.x,
                  ),
                ),
                color: context.colorScheme.surfaceContainer,
              ),
              child: Row(
                children: [
                  AppShimmerBox(
                    width: 32,
                    height: 32,
                    borderRadius: context.smallBorderRadius,
                  ),
                  context.smallSpacing,
                  const AppShimmerText(width: 180, height: 20),
                ],
              ),
            ),

            // Content
            Padding(
              padding: context.defaultPadding,
              child: Column(
                children: [
                  _buildSkeletonSummaryRow(context),
                  context.defaultSpacing,
                  _buildSkeletonSummaryRow(context),
                  context.defaultSpacing,
                  _buildSkeletonSummaryRow(context),
                  context.largeSpacing,

                  Container(
                    height: 1,
                    width: double.infinity,
                    color: context.colorScheme.outline.withOpacity(0.3),
                  ),

                  context.largeSpacing,

                  // Total Section
                  Container(
                    padding: context.defaultPadding,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainer.withOpacity(
                        0.5,
                      ),
                      borderRadius: context.defaultBorderRadius,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppShimmerBox(
                              width: 24,
                              height: 24,
                              borderRadius: context.smallBorderRadius,
                            ),
                            context.smallSpacing,
                            const AppShimmerText(width: 140, height: 18),
                          ],
                        ),
                        const AppShimmerText(width: 100, height: 24),
                      ],
                    ),
                  ),

                  context.defaultSpacing,

                  // Info Container
                  Container(
                    padding: context.defaultPadding,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainer.withOpacity(
                        0.3,
                      ),
                      borderRadius: context.smallBorderRadius,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppShimmerBox(
                          width: 16,
                          height: 16,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        context.smallSpacing,
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppShimmerText(
                                width: double.infinity,
                                height: 12,
                              ),
                              SizedBox(height: 4),
                              AppShimmerText(width: 150, height: 12),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildSkeletonSummaryRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            AppShimmerBox(
              width: 18,
              height: 18,
              borderRadius: BorderRadius.circular(9),
            ),
            context.smallSpacing,
            const AppShimmerText(width: 120, height: 14),
          ],
        ),
        const AppShimmerText(width: 80, height: 14),
      ],
    );
  }
}
