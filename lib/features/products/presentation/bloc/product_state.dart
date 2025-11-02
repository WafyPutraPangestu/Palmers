import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitialState extends ProductState {}

class ProductLoadingState extends ProductState {
  final ProductStateType type;

  const ProductLoadingState({this.type = ProductStateType.products});

  @override
  List<Object?> get props => [type];
}

class ProductLoadedState extends ProductState {
  final List<ProductEntity> products;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;
  final String? currentSearch;
  final int? currentCategoryId;
  final double? currentMinPrice;
  final double? currentMaxPrice;
  final String? currentSortBy;
  final bool? currentIsActive;
  final bool? currentInStock;

  const ProductLoadedState({
    required this.products,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.currentSearch,
    this.currentCategoryId,
    this.currentMinPrice,
    this.currentMaxPrice,
    this.currentSortBy,
    this.currentIsActive,
    this.currentInStock,
  });

  ProductLoadedState copyWith({
    List<ProductEntity>? products,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
    String? currentSearch,
    int? currentCategoryId,
    double? currentMinPrice,
    double? currentMaxPrice,
    String? currentSortBy,
    bool? currentIsActive,
    bool? currentInStock,
    Map<String, dynamic>? filters,
  }) {
    return ProductLoadedState(
      products: products ?? this.products,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      currentSearch: currentSearch ?? this.currentSearch,
      currentCategoryId: currentCategoryId ?? this.currentCategoryId,
      currentMinPrice: currentMinPrice ?? this.currentMinPrice,
      currentMaxPrice: currentMaxPrice ?? this.currentMaxPrice,
      currentSortBy: currentSortBy ?? this.currentSortBy,
      currentIsActive: currentIsActive ?? this.currentIsActive,
      currentInStock: currentInStock ?? this.currentInStock,
    );
  }

  @override
  List<Object?> get props => [
    products,
    hasMore,
    isLoadingMore,
    nextCursor,
    currentSearch,
    currentCategoryId,
    currentMinPrice,
    currentMaxPrice,
    currentSortBy,
    currentIsActive,
    currentInStock,
  ];
}

class ProductErrorState extends ProductState {
  final String message;
  final ProductStateType errorType;
  final List<ProductEntity>? existingProducts;

  const ProductErrorState(
    this.message, {
    this.errorType = ProductStateType.products,
    this.existingProducts,
  });

  @override
  List<Object?> get props => [message, errorType, existingProducts];
}

enum ProductStateType { products, loadMore }
