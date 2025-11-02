import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

abstract class FeaturedProductsState extends Equatable {
  const FeaturedProductsState();

  @override
  List<Object?> get props => [];
}

class FeaturedProductsInitialState extends FeaturedProductsState {}

class FeaturedProductsLoadingState extends FeaturedProductsState {}

class FeaturedProductsLoadedState extends FeaturedProductsState {
  final List<ProductEntity> products;

  const FeaturedProductsLoadedState({required this.products});

  @override
  List<Object?> get props => [products];
}

class FeaturedProductsErrorState extends FeaturedProductsState {
  final String message;

  const FeaturedProductsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
