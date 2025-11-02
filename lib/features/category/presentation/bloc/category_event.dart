import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoriesEvent extends CategoryEvent {
  final bool refresh;
  final int? perPage;
  final String? search;
  final bool? hasProducts;

  const LoadCategoriesEvent({
    this.refresh = false,
    this.perPage,
    this.search,
    this.hasProducts,
  });

  @override
  List<Object?> get props => [refresh, perPage, search, hasProducts];
}

class LoadMoreCategoriesEvent extends CategoryEvent {}

class RefreshCategoriesEvent extends CategoryEvent {
  final int? perPage;
  final String? search;
  final bool? hasProducts;

  const RefreshCategoriesEvent({this.perPage, this.search, this.hasProducts});

  @override
  List<Object?> get props => [perPage, search, hasProducts];
}

class DeleteCategoryEvent extends CategoryEvent {
  final int categoryId;

  const DeleteCategoryEvent(this.categoryId);

  @override
  List<Object> get props => [categoryId];
}
