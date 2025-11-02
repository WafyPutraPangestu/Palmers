import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_state.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_state.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_card_skeleton.dart';
import 'package:palmers/features/rating/presentation/widgets/rating_form.dart';

class RatingUpsertPage extends StatefulWidget {
  final int? productId;
  final int? ratingId;

  const RatingUpsertPage({super.key, this.productId, this.ratingId});

  @override
  State<RatingUpsertPage> createState() => _RatingUpsertPageState();
}

class _RatingUpsertPageState extends State<RatingUpsertPage>
    with ErrorHandlerMixin {
  bool get isEditing => widget.ratingId != null;
  bool get isCreating => widget.productId != null && widget.ratingId == null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      context.read<RatingDetailBloc>().add(
        LoadRatingDetailEvent(ratingId: widget.ratingId!),
      );
    } else if (widget.productId != null) {
      context.read<RatingDetailBloc>().add(
        LoadUserRatingForProductEvent(productId: widget.productId!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Rating' : 'Tulis Rating'),
        backgroundColor: context.colorScheme.primary,
        foregroundColor: context.colorScheme.onPrimary,
        elevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<RatingActionsBloc, RatingActionsState>(
            listener: (context, state) {
              if (state is RatingActionsSuccessState) {
                context.showSuccessSnackBar(state.message);
                NavigationHelper.pop();

                if (state.rating != null) {
                  NavigationHelper.goToRatingDetail(state.rating!.id);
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

  Widget _buildBody() {
    if (isCreating) {
      return BlocBuilder<RatingActionsBloc, RatingActionsState>(
        builder: (context, actionsState) {
          return BlocBuilder<RatingDetailBloc, RatingDetailState>(
            builder: (context, detailState) {
              if (detailState is UserRatingForProductLoadedState) {
                return _buildExistingRatingInfo(detailState);
              }

              final bool isLoading =
                  actionsState is RatingActionsLoadingState &&
                  actionsState.type == RatingActionType.create;

              return RatingForm(
                productId: widget.productId!,
                onSubmit: _handleCreateRating,
                isLoading: isLoading,
              );
            },
          );
        },
      );
    }

    if (isEditing) {
      return BlocBuilder<RatingDetailBloc, RatingDetailState>(
        builder: (context, state) {
          return switch (state) {
            RatingDetailInitialState() => const RatingFormSkeleton(),
            RatingDetailLoadingState() => const RatingFormSkeleton(),
            RatingDetailLoadedState() => _buildEditingForm(state),
            RatingDetailErrorState() => _buildErrorContent(state),
            _ => const RatingFormSkeleton(),
          };
        },
      );
    }

    return _buildInvalidState();
  }

  Widget _buildExistingRatingInfo(UserRatingForProductLoadedState state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            color: context.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning,
                        color: context.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rating Sudah Ada',
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Anda sudah memberikan rating untuk produk ini. '
                    'Anda dapat mengedit rating yang sudah ada.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => NavigationHelper.goToRatingUpsert(
                        ratingId: state.rating.id,
                      ),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Rating Existing'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditingForm(RatingDetailLoadedState state) {
    return BlocBuilder<RatingActionsBloc, RatingActionsState>(
      builder: (context, actionsState) {
        final bool isLoading =
            actionsState is RatingActionsLoadingState &&
            actionsState.type == RatingActionType.update;

        return RatingForm(
          initialData: _mapRatingDetailToFormData(state.rating),
          onSubmit: _handleUpdateRating,
          isLoading: isLoading,
        );
      },
    );
  }

  Widget _buildErrorContent(RatingDetailErrorState state) {
    return getErrorWidgetFromMessage(
      state.message,
      onRetry: () {
        if (isEditing) {
          context.read<RatingDetailBloc>().add(
            LoadRatingDetailEvent(ratingId: widget.ratingId!),
          );
        } else if (widget.productId != null) {
          context.read<RatingDetailBloc>().add(
            LoadUserRatingForProductEvent(productId: widget.productId!),
          );
        }
      },
      showBackButton: true,
    );
  }

  Widget _buildInvalidState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: context.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Parameter Tidak Valid',
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Halaman ini memerlukan product ID untuk membuat rating baru '
              'atau rating ID untuk mengedit rating yang ada.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => NavigationHelper.pop(),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleCreateRating({
    required int rating,
    String? review,
    required List<String> imagePaths,
  }) {
    if (widget.productId == null) return;

    context.read<RatingActionsBloc>().add(
      CreateRatingEvent(
        productId: widget.productId!,
        rating: rating,
        review: review,
        imagePaths: imagePaths,
      ),
    );
  }

  void _handleUpdateRating({
    required int rating,
    String? review,
    required List<String> imagePaths,
  }) {
    if (widget.ratingId == null) return;

    context.read<RatingActionsBloc>().add(
      UpdateRatingEvent(
        ratingId: widget.ratingId!,
        rating: rating,
        review: review,
        imagePaths: imagePaths,
      ),
    );
  }

  Map<String, dynamic> _mapRatingDetailToFormData(dynamic ratingDetail) {
    return {
      'rating': ratingDetail.rating,
      'review': ratingDetail.review,
      'product_id': ratingDetail.product?.id,
      'product_name': ratingDetail.product?.name,
      'product_image_url': ratingDetail.product?.primaryImageUrl,
      'images': ratingDetail.images
          .map(
            (image) => {
              'id': image.id,
              'url': image.url,
              'path': image.path,
              'order': image.order,
            },
          )
          .toList(),
    };
  }
}
