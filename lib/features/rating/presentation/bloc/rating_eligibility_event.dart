import 'package:equatable/equatable.dart';

abstract class RatingEligibilityEvent extends Equatable {
  const RatingEligibilityEvent();

  @override
  List<Object?> get props => [];
}

class CheckRatingEligibilityEvent extends RatingEligibilityEvent {
  final int productId;

  const CheckRatingEligibilityEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}
