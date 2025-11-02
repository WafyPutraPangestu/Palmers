import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/product_detail_entity.dart';

abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

class ProductDetailInitialState extends ProductDetailState {}

class ProductDetailLoadingState extends ProductDetailState {
  final String slug;

  const ProductDetailLoadingState({required this.slug});

  @override
  List<Object?> get props => [slug];
}

class ProductDetailLoadedState extends ProductDetailState {
  final ProductDetailEntity product;
  final List<ProductEntity> relatedProducts;
  final bool isLoadingRelated;

  const ProductDetailLoadedState({
    required this.product,
    required this.relatedProducts,
    this.isLoadingRelated = false,
  });

  ProductDetailLoadedState copyWith({
    ProductDetailEntity? product,
    List<ProductEntity>? relatedProducts,
    bool? isLoadingRelated,
  }) {
    return ProductDetailLoadedState(
      product: product ?? this.product,
      relatedProducts: relatedProducts ?? this.relatedProducts,
      isLoadingRelated: isLoadingRelated ?? this.isLoadingRelated,
    );
  }

  @override
  List<Object?> get props => [product, relatedProducts, isLoadingRelated];
}

class ProductDetailErrorState extends ProductDetailState {
  final String message;

  const ProductDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
