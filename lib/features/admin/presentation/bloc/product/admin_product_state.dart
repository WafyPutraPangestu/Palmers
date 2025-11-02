import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

abstract class AdminProductState extends Equatable {
  const AdminProductState();

  @override
  List<Object?> get props => [];
}

class AdminProductInitialState extends AdminProductState {}

class AdminProductLoadingState extends AdminProductState {
  final AdminProductStateType type;

  const AdminProductLoadingState({this.type = AdminProductStateType.products});

  @override
  List<Object?> get props => [type];
}

class AdminProductLoadedState extends AdminProductState {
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

  const AdminProductLoadedState({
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

  AdminProductLoadedState copyWith({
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
  }) {
    return AdminProductLoadedState(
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

class AdminProductErrorState extends AdminProductState {
  final String message;
  final AdminProductStateType errorType;
  final List<ProductEntity>? existingProducts;

  const AdminProductErrorState(
    this.message, {
    this.errorType = AdminProductStateType.products,
    this.existingProducts,
  });

  @override
  List<Object?> get props => [message, errorType, existingProducts];
}

class AdminProductActionSuccessState extends AdminProductState {
  final String message;
  final AdminProductActionType actionType;

  const AdminProductActionSuccessState({
    required this.message,
    required this.actionType,
  });

  @override
  List<Object?> get props => [message, actionType];
}

enum AdminProductStateType { products, loadMore, delete }

enum AdminProductActionType { delete }
