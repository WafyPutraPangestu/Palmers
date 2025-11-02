import 'package:equatable/equatable.dart';

abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductDetailEvent extends ProductDetailEvent {
  final String slug;
  final bool refresh;

  const LoadProductDetailEvent({required this.slug, this.refresh = false});

  @override
  List<Object?> get props => [slug, refresh];
}

class LoadRelatedProductsEvent extends ProductDetailEvent {
  final int productId;
  final int limit;

  const LoadRelatedProductsEvent({required this.productId, this.limit = 4});

  @override
  List<Object?> get props => [productId, limit];
}

class RefreshProductDetailEvent extends ProductDetailEvent {
  final String slug;

  const RefreshProductDetailEvent({required this.slug});

  @override
  List<Object?> get props => [slug];
}
