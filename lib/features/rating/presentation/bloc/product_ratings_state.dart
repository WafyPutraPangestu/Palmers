import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

abstract class ProductRatingsState extends Equatable {
  const ProductRatingsState();

  @override
  List<Object?> get props => [];
}

class ProductRatingsInitialState extends ProductRatingsState {}

class ProductRatingsLoadingState extends ProductRatingsState {
  const ProductRatingsLoadingState();
}

class ProductRatingsLoadedState extends ProductRatingsState {
  final List<RatingEntity> ratings;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;
  final int currentPerPage;
  final int productId;

  const ProductRatingsLoadedState({
    required this.ratings,
    required this.productId,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.currentPerPage = 15,
  });

  ProductRatingsLoadedState copyWith({
    List<RatingEntity>? ratings,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
    int? currentPerPage,
    int? productId,
  }) {
    return ProductRatingsLoadedState(
      ratings: ratings ?? this.ratings,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      currentPerPage: currentPerPage ?? this.currentPerPage,
      productId: productId ?? this.productId,
    );
  }

  @override
  List<Object?> get props => [
    ratings,
    hasMore,
    isLoadingMore,
    nextCursor,
    currentPerPage,
    productId,
  ];
}

class ProductRatingsErrorState extends ProductRatingsState {
  final String message;
  final List<RatingEntity>? existingRatings;
  final int? productId;

  const ProductRatingsErrorState(
    this.message, {
    this.existingRatings,
    this.productId,
  });

  @override
  List<Object?> get props => [message, existingRatings, productId];
}
