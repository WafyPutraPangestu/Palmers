import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  final bool refresh;
  final String? search;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final bool? isActive;
  final bool? inStock;
  final Map<String, dynamic>? filters;

  const LoadProductsEvent({
    this.refresh = false,
    this.search,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.isActive,
    this.inStock,
    this.filters,
  });

  @override
  List<Object?> get props => [
    refresh,
    search,
    categoryId,
    minPrice,
    maxPrice,
    sortBy,
    isActive,
    inStock,
  ];
}

class LoadMoreProductsEvent extends ProductEvent {}

class RefreshProductsEvent extends ProductEvent {
  const RefreshProductsEvent();

  @override
  List<Object?> get props => [];
}

class SearchProductsEvent extends ProductEvent {
  final String search;

  const SearchProductsEvent({required this.search});

  @override
  List<Object?> get props => [search];
}

class FilterProductsEvent extends ProductEvent {
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final bool? isActive;
  final bool? inStock;

  const FilterProductsEvent({
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.isActive,
    this.inStock,
  });

  @override
  List<Object?> get props => [
    categoryId,
    minPrice,
    maxPrice,
    isActive,
    inStock,
  ];
}

class SortProductsEvent extends ProductEvent {
  final String sortBy;

  const SortProductsEvent({required this.sortBy});

  @override
  List<Object?> get props => [sortBy];
}
