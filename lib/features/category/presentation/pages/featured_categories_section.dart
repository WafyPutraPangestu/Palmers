import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';
import 'package:palmers/features/category/presentation/bloc/featured_categories_event.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import 'package:palmers/core/widgets/skeleton_container.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/featured_categories_bloc.dart';
import '../bloc/featured_categories_state.dart';
import '../widgets/featured_category_chip.dart';

class FeaturedCategoriesSection extends StatefulWidget with ErrorHandlerMixin {
  const FeaturedCategoriesSection({super.key});

  @override
  State<FeaturedCategoriesSection> createState() =>
      _FeaturedCategoriesSectionState();
}

class _FeaturedCategoriesSectionState extends State<FeaturedCategoriesSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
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
    return BlocListener<FeaturedCategoriesBloc, FeaturedCategoriesState>(
      listener: (context, state) {
        if (state is FeaturedCategoriesLoadedState) {
          _animationController.forward();
        }
      },
      child: BlocBuilder<FeaturedCategoriesBloc, FeaturedCategoriesState>(
        builder: (context, state) {
          if (state is FeaturedCategoriesLoadingState) {
            return _buildLoadingState(context);
          }

          if (state is FeaturedCategoriesLoadedState) {
            if (state.categories.isEmpty) {
              return const SizedBox.shrink();
            }
            return _buildLoadedState(context, state.categories);
          }

          if (state is FeaturedCategoriesErrorState) {
            return widget.buildInlineError(
              context,
              state.message,
              title: 'Gagal Memuat Kategori Populer',
              onRetry: () {
                context.read<FeaturedCategoriesBloc>().add(
                  const LoadFeaturedCategoriesEvent(),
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
    List<CategoryEntity> featuredCategories,
  ) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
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
                            color: context.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.borderRadius,
                            ),
                          ),
                          child: Icon(
                            Icons.star,
                            size: 16,
                            color: context.colorScheme.primary,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'Kategori Populer',
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => context.goToCategories(),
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
                height: 50,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: featuredCategories.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final category = featuredCategories[index];
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      curve: Curves.easeOutBack,
                      child: FeaturedCategoryChip(
                        category: category,
                        onTap: () => context.goToCategoryDetail(category.slug),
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
      margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            child: Row(
              children: [
                SkeletonContainer.circular(size: 24),
                SizedBox(width: AppSpacing.sm),
                SkeletonContainer.rounded(width: 140, height: 20, radius: 4),
                const Spacer(),
                SkeletonContainer.rounded(width: 80, height: 16, radius: 4),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.md),

          Container(
            height: 50,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 6,
              separatorBuilder: (context, index) =>
                  SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                return SkeletonContainer.rounded(
                  width: 100 + (index % 3 * 20).toDouble(),
                  height: 40,
                  radius: 20,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
