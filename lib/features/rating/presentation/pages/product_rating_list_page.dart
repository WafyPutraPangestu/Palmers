import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/rating/presentation/bloc/product_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/product_ratings_event.dart';
import 'package:palmers/features/rating/presentation/bloc/product_ratings_state.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_state.dart';
import 'package:palmers/features/rating/presentation/widgets/product_rating_stats_card.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card_skeleton.dart';

class ProductRatingListPage extends StatefulWidget {
  final int productId;
  final String productName;

  const ProductRatingListPage({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  State<ProductRatingListPage> createState() => _ProductRatingListPageState();
}

class _ProductRatingListPageState extends State<ProductRatingListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();
    _loadInitialData();
    _fadeController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  void _loadInitialData() {
    context.read<ProductRatingsBloc>().add(
      RefreshProductRatingsEvent(productId: widget.productId),
    );
    context.read<RatingEligibilityBloc>().add(
      CheckRatingEligibilityEvent(productId: widget.productId),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ProductRatingsBloc>().add(
        LoadMoreProductRatingsEvent(productId: widget.productId),
      );
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          AppSliverAppBar(
            title: widget.productName,
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshRatings,
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 8),
            ],
          ),
          _buildRatingEligibilitySection(),
          _buildRatingContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildRatingEligibilitySection() {
    return BlocBuilder<RatingEligibilityBloc, RatingEligibilityState>(
      builder: (context, state) {
        if (state is RatingEligibilityLoadedState &&
            state.eligibility.canRate) {
          return SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => NavigationHelper.goToRatingUpsert(
                  productId: widget.productId,
                ),
                icon: const Icon(Icons.rate_review),
                label: const Text('Beri Rating & Ulasan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colorScheme.primary,
                  foregroundColor: context.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildRatingContent() {
    return BlocConsumer<ProductRatingsBloc, ProductRatingsState>(
      listener: (context, state) {
        if (state is ProductRatingsErrorState) {
          if (state.existingRatings == null) {
            // Show error message for initial load
          } else {
            context.showErrorSnackBar('Gagal memuat rating selanjutnya');
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          ProductRatingsInitialState() => _buildLoadingSkeletons(),
          ProductRatingsLoadingState() => _buildLoadingSkeletons(),
          ProductRatingsLoadedState() => _buildLoadedContent(state),
          ProductRatingsErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(ProductRatingsLoadedState state) {
    if (state.ratings.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Semua Rating (${state.ratings.length})',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        AppAnimatedSliverList(
          items: state.ratings,
          isLoading: state.isLoadingMore,
          skeletonBuilder: () => const RatingCardSkeleton(),
          skeletonCount: 3,
          itemBuilder: (rating, index) =>
              RatingCard(rating: rating, showProductInfo: false),
        ),
      ],
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    return AppEmptyStateWidget(
      type: EmptyStateType.rating,
      title: 'Belum Ada Rating',
      message:
          'Produk ini belum memiliki rating.\nJadilah yang pertama memberikan rating!',
      buttonText: 'Muat Ulang',
      onAction: _refreshRatings,
    );
  }

  Widget _buildErrorContent(ProductRatingsErrorState state) {
    if (state.existingRatings?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshRatings,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(ProductRatingsErrorState state) {
    final ratings = state.existingRatings!;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Semua Rating (${ratings.length})',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    // TODO: Implement filter/sort functionality
                  },
                  icon: const Icon(Icons.filter_list, size: 20),
                  label: const Text('Filter'),
                ),
              ],
            ),
          ),
        ),
        AppAnimatedSliverList(
          items: ratings,
          itemBuilder: (rating, index) => RatingCard(
            rating: rating,
            onTap: () => NavigationHelper.goToRatingDetail(rating.id),
            showProductInfo: false,
          ),
        ),
        SliverToBoxAdapter(
          child: buildLoadMoreErrorFooter(
            context,
            state.message,
            onRetry: _refreshRatings,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletons() {
    return const RatingListSkeleton();
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<ProductRatingsBloc, ProductRatingsState>(
      builder: (context, state) {
        if (state is ProductRatingsLoadedState && state.ratings.isNotEmpty) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () => state.ratings.isNotEmpty,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _refreshRatings() {
    context.read<ProductRatingsBloc>().add(
      RefreshProductRatingsEvent(productId: widget.productId),
    );
    context.read<RatingEligibilityBloc>().add(
      CheckRatingEligibilityEvent(productId: widget.productId),
    );
  }
}
