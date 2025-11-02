import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_state.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_state.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_event.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card_skeleton.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_detail_content.dart';

class RatingDetailPage extends StatefulWidget {
  final int ratingId;

  const RatingDetailPage({super.key, required this.ratingId});

  @override
  State<RatingDetailPage> createState() => _RatingDetailPageState();
}

class _RatingDetailPageState extends State<RatingDetailPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadRatingDetail();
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

  void _loadRatingDetail() {
    context.read<RatingDetailBloc>().add(
      LoadRatingDetailEvent(ratingId: widget.ratingId),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: FadeTransition(
          opacity: _fadeAnimation,
          child: const Text('Detail Rating'),
        ),
        backgroundColor: context.colorScheme.primary,
        foregroundColor: context.colorScheme.onPrimary,
        elevation: 0,
        // actions: _buildAppBarActions(),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<RatingActionsBloc, RatingActionsState>(
            listener: (context, state) {
              if (state is RatingActionsSuccessState) {
                if (state.actionType == RatingActionType.delete) {
                  context.showSuccessSnackBar(state.message);
                  context.read<UserRatingsBloc>().add(
                    const RefreshUserRatingsEvent(),
                  );
                  NavigationHelper.pop();
                } else {
                  context.showSuccessSnackBar(state.message);
                  _loadRatingDetail();
                }
              } else if (state is RatingActionsErrorState) {
                context.showErrorSnackBar(state.message);
              }
            },
          ),
        ],
        child: _buildBody(),
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      BlocBuilder<RatingDetailBloc, RatingDetailState>(
        builder: (context, state) {
          if (state is RatingDetailLoadedState) {
            return PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    NavigationHelper.goToRatingUpsert(
                      ratingId: widget.ratingId,
                    );
                    break;
                  case 'delete':
                    _showDeleteConfirmation();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit Rating'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus Rating', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
      const SizedBox(width: 8),
    ];
  }

  Widget _buildBody() {
    return BlocBuilder<RatingDetailBloc, RatingDetailState>(
      builder: (context, state) {
        return switch (state) {
          RatingDetailInitialState() => const RatingDetailSkeleton(),
          RatingDetailLoadingState() => const RatingDetailSkeleton(),
          RatingDetailLoadedState() => _buildLoadedContent(state),
          UserRatingForProductLoadedState() => _buildUserRatingContent(state),
          RatingDetailErrorState() => _buildErrorContent(state),
          _ => const RatingDetailSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadedContent(RatingDetailLoadedState state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          RatingDetailContent(
            rating: state.rating,
            showProductInfo: true,
            showUserInfo: true,
          ),
          const SizedBox(height: 24),
          // _buildActionButtons(state.rating.id),
        ],
      ),
    );
  }

  Widget _buildUserRatingContent(UserRatingForProductLoadedState state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          RatingDetailContent(
            rating: state.rating,
            showProductInfo: true,
            showUserInfo: true,
          ),
          const SizedBox(height: 24),
          // _buildActionButtons(state.rating.id),
        ],
      ),
    );
  }

  Widget _buildActionButtons(int ratingId) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () =>
                  NavigationHelper.goToRatingUpsert(ratingId: ratingId),
              icon: const Icon(Icons.edit),
              label: const Text('Edit Rating'),
            ),
          ),
          const SizedBox(width: 12),
          BlocBuilder<RatingActionsBloc, RatingActionsState>(
            builder: (context, state) {
              final isLoading =
                  state is RatingActionsLoadingState &&
                  state.type == RatingActionType.delete;

              return ElevatedButton.icon(
                onPressed: isLoading ? null : () => _showDeleteConfirmation(),
                icon: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete),
                label: Text(isLoading ? 'Menghapus...' : 'Hapus'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent(RatingDetailErrorState state) {
    return getErrorWidgetFromMessage(
      state.message,
      onRetry: _loadRatingDetail,
      showBackButton: true,
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Rating'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus rating ini? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          BlocBuilder<RatingActionsBloc, RatingActionsState>(
            builder: (context, state) {
              final isLoading =
                  state is RatingActionsLoadingState &&
                  state.type == RatingActionType.delete;

              return ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        context.read<RatingActionsBloc>().add(
                          DeleteRatingEvent(ratingId: widget.ratingId),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text('Hapus'),
              );
            },
          ),
        ],
      ),
    );
  }
}
