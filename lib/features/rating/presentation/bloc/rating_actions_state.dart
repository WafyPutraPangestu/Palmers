import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';

abstract class RatingActionsState extends Equatable {
  const RatingActionsState();

  @override
  List<Object?> get props => [];
}

class RatingActionsInitialState extends RatingActionsState {}

class RatingActionsLoadingState extends RatingActionsState {
  final RatingActionType type;

  const RatingActionsLoadingState({required this.type});

  @override
  List<Object?> get props => [type];
}

class RatingActionsSuccessState extends RatingActionsState {
  final String message;
  final RatingActionType actionType;
  final RatingDetailEntity? rating;

  const RatingActionsSuccessState({
    required this.message,
    required this.actionType,
    this.rating,
  });

  @override
  List<Object?> get props => [message, actionType, rating];
}

class RatingActionsErrorState extends RatingActionsState {
  final String message;
  final RatingActionType actionType;

  const RatingActionsErrorState(this.message, {required this.actionType});

  @override
  List<Object?> get props => [message, actionType];
}

enum RatingActionType { create, update, delete }
