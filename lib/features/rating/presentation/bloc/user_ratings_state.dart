import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

abstract class UserRatingsState extends Equatable {
  const UserRatingsState();

  @override
  List<Object?> get props => [];
}

class UserRatingsInitialState extends UserRatingsState {}

class UserRatingsLoadingState extends UserRatingsState {
  const UserRatingsLoadingState();
}

class UserRatingsLoadedState extends UserRatingsState {
  final List<RatingEntity> ratings;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;
  final int currentPerPage;

  const UserRatingsLoadedState({
    required this.ratings,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.currentPerPage = 15,
  });

  UserRatingsLoadedState copyWith({
    List<RatingEntity>? ratings,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
    int? currentPerPage,
  }) {
    return UserRatingsLoadedState(
      ratings: ratings ?? this.ratings,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      currentPerPage: currentPerPage ?? this.currentPerPage,
    );
  }

  @override
  List<Object?> get props => [
    ratings,
    hasMore,
    isLoadingMore,
    nextCursor,
    currentPerPage,
  ];
}

class UserRatingsErrorState extends UserRatingsState {
  final String message;
  final List<RatingEntity>? existingRatings;

  const UserRatingsErrorState(this.message, {this.existingRatings});

  @override
  List<Object?> get props => [message, existingRatings];
}
