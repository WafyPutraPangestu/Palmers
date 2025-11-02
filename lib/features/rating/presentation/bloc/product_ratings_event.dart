import 'package:equatable/equatable.dart';

abstract class ProductRatingsEvent extends Equatable {
  const ProductRatingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductRatingsEvent extends ProductRatingsEvent {
  final int productId;
  final bool refresh;
  final int perPage;

  const LoadProductRatingsEvent({
    required this.productId,
    this.refresh = false,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [productId, refresh, perPage];
}

class LoadMoreProductRatingsEvent extends ProductRatingsEvent {
  final int productId;

  const LoadMoreProductRatingsEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class RefreshProductRatingsEvent extends ProductRatingsEvent {
  final int productId;
  final int perPage;

  const RefreshProductRatingsEvent({
    required this.productId,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [productId, perPage];
}
