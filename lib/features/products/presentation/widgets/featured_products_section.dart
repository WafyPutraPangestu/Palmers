import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_event.dart';
import 'package:palmers/features/products/presentation/widgets/product_card.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import 'package:palmers/core/widgets/skeleton_container.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/featured_products_bloc.dart';
import '../bloc/featured_products_state.dart';

class FeaturedProductsSection extends StatefulWidget with ErrorHandlerMixin {
  const FeaturedProductsSection({super.key});

  @override
  State<FeaturedProductsSection> createState() =>
      _FeaturedProductsSectionState();
}

class _FeaturedProductsSectionState extends State<FeaturedProductsSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeaturedProductsBloc, FeaturedProductsState>(
      listener: (context, state) {
        if (state is FeaturedProductsLoadedState) {
          _animationController.forward();
        }
      },
      child: BlocBuilder<FeaturedProductsBloc, FeaturedProductsState>(
        builder: (context, state) {
          if (state is FeaturedProductsLoadingState) {
            return _buildLoadingState(context);
          }

          if (state is FeaturedProductsLoadedState) {
            if (state.products.isEmpty) {
              return const SizedBox.shrink();
            }
            return _buildLoadedState(context, state.products);
          }

          if (state is FeaturedProductsErrorState) {
            return widget.buildInlineError(
              context,
              state.message,
              title: 'Gagal Memuat Produk Unggulan',
              onRetry: () {
                context.read<FeaturedProductsBloc>().add(
                  const LoadFeaturedProductsEvent(),
                );
              },
            );
          }

          return _buildLoadingState(context);
        },
      ),
    );
  }

  Widget _buildLoadedState(
    BuildContext context,
    List<ProductEntity> featuredProducts,
  ) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: context.colorScheme.secondary.withOpacity(
                              0.15,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.borderRadius,
                            ),
                          ),
                          child: Icon(
                            Icons.trending_up,
                            size: 16,
                            color: context.colorScheme.secondary,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'Produk Unggulan',
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => context.goToProducts(),
                      icon: const Icon(Icons.arrow_forward_ios, size: 14),
                      label: const Text('Lihat'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: AppSpacing.md),

              Container(
                height: 360,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: featuredProducts.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final product = featuredProducts[index];
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 400 + (index * 100)),
                      curve: Curves.easeOutBack,
                      width: 180,
                      child: ProductCard(
                        product: product,
                        showCategory: false,
                        onTap: () => context.goToProductDetail(product.slug),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            child: Row(
              children: [
                SkeletonContainer.circular(size: 24),
                SizedBox(width: AppSpacing.sm),
                SkeletonContainer.rounded(width: 160, height: 20, radius: 4),
                const Spacer(),
                SkeletonContainer.rounded(width: 80, height: 16, radius: 4),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.md),

          Container(
            height: 340,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              separatorBuilder: (context, index) =>
                  SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                return Container(
                  width: 180,
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.borderRadiusLg,
                      ),
                      side: BorderSide(
                        color: context.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonContainer.rounded(
                          width: double.infinity,
                          height: 140,
                          radius: AppSpacing.borderRadiusLg,
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SkeletonContainer.rounded(
                                  width: double.infinity,
                                  height: 14,
                                  radius: 4,
                                ),
                                SizedBox(height: AppSpacing.sm),
                                SkeletonContainer.rounded(
                                  width: 100,
                                  height: 12,
                                  radius: 4,
                                ),
                                SizedBox(height: AppSpacing.sm),
                                SkeletonContainer.rounded(
                                  width: 80,
                                  height: 16,
                                  radius: 4,
                                ),
                                const Spacer(),
                                SkeletonContainer.rounded(
                                  width: double.infinity,
                                  height: 32,
                                  radius: AppSpacing.borderRadius,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
