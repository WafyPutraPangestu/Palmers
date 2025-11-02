// lib/features/admin/presentation/bloc/product/admin_product_event.dart
import 'package:equatable/equatable.dart';

abstract class AdminProductEvent extends Equatable {
  const AdminProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadAdminProductsEvent extends AdminProductEvent {
  final bool refresh;
  final String? search;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final bool? isActive;
  final bool? inStock;

  const LoadAdminProductsEvent({
    this.refresh = false,
    this.search,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.isActive,
    this.inStock,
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

class LoadMoreAdminProductsEvent extends AdminProductEvent {}

class RefreshAdminProductsEvent extends AdminProductEvent {
  final String? search;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final bool? isActive;
  final bool? inStock;

  const RefreshAdminProductsEvent({
    this.search,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.isActive,
    this.inStock,
  });

  @override
  List<Object?> get props => [
    search,
    categoryId,
    minPrice,
    maxPrice,
    sortBy,
    isActive,
    inStock,
  ];
}

class DeleteProductEvent extends AdminProductEvent {
  final String productId;

  const DeleteProductEvent(this.productId);

  @override
  List<Object> get props => [productId];
}
