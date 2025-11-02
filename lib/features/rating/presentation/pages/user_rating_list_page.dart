import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/app_router.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_event.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_state.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card_skeleton.dart';

class UserRatingListPage extends StatefulWidget {
  const UserRatingListPage({super.key});

  @override
  State<UserRatingListPage> createState() => _UserRatingListPageState();
}

class _UserRatingListPageState extends State<UserRatingListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();
    context.read<UserRatingsBloc>().add(const RefreshUserRatingsEvent());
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

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<UserRatingsBloc>().add(LoadMoreUserRatingsEvent());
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
            title: 'Rating Saya',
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
          _buildRatingContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildRatingContent() {
    return BlocConsumer<UserRatingsBloc, UserRatingsState>(
      listener: (context, state) {
        if (state is UserRatingsErrorState) {
          if (state.existingRatings == null) {
          } else {
            context.showErrorSnackBar('Gagal memuat data selanjutnya');
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          UserRatingsInitialState() => _buildLoadingSkeletons(),
          UserRatingsLoadingState() => _buildLoadingSkeletons(),
          UserRatingsLoadedState() => _buildLoadedContent(state),
          UserRatingsErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(UserRatingsLoadedState state) {
    if (state.ratings.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    AppLogger.info("DATA RATINGS: ${state.ratings}");

    return AppAnimatedSliverList(
      items: state.ratings,
      isLoading: state.isLoadingMore,
      skeletonBuilder: () => const RatingCardSkeleton(),
      skeletonCount: 3,
      itemBuilder: (rating, index) => RatingCard(
        rating: rating,
        onTap: () => NavigationHelper.goToRatingDetail(rating.id),
        onEdit: () => NavigationHelper.goToRatingUpsert(ratingId: rating.id),
        showProductInfo: true,
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    return AppEmptyStateWidget(
      type: EmptyStateType.rating,
      title: 'Belum Ada Rating',
      message: 'Rating akan muncul di sini setelah ditambahkan',
      buttonText: 'Muat Ulang',
      onAction: _refreshRatings,
    );
  }

  Widget _buildErrorContent(UserRatingsErrorState state) {
    if (state.existingRatings?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshRatings,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(UserRatingsErrorState state) {
    final ratings = state.existingRatings!;

    return SliverMainAxisGroup(
      slivers: [
        AppAnimatedSliverList(
          items: ratings,
          itemBuilder: (rating, index) => RatingCard(
            rating: rating,
            onTap: () => NavigationHelper.goToRatingDetail(rating.id),
            onEdit: () =>
                NavigationHelper.goToRatingUpsert(ratingId: rating.id),
            showProductInfo: true,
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
    return BlocBuilder<UserRatingsBloc, UserRatingsState>(
      builder: (context, state) {
        if (state is UserRatingsLoadedState && state.ratings.isNotEmpty) {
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
    context.read<UserRatingsBloc>().add(const RefreshUserRatingsEvent());
  }
}
