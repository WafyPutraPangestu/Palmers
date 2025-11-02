import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';

abstract class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

class CategoryInitialState extends CategoryState {}

class CategoryLoadingState extends CategoryState {
  final CategoryStateType type;

  const CategoryLoadingState({this.type = CategoryStateType.categories});

  @override
  List<Object?> get props => [type];
}

class CategoryLoadedState extends CategoryState {
  final List<CategoryEntity> categories;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;
  final String? currentSearch;
  final bool? currentHasProducts;
  final int? currentPerPage;

  const CategoryLoadedState({
    required this.categories,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.currentSearch,
    this.currentHasProducts,
    this.currentPerPage,
  });

  CategoryLoadedState copyWith({
    List<CategoryEntity>? categories,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
    String? currentSearch,
    bool? currentHasProducts,
    int? currentPerPage,
  }) {
    return CategoryLoadedState(
      categories: categories ?? this.categories,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      currentSearch: currentSearch ?? this.currentSearch,
      currentHasProducts: currentHasProducts ?? this.currentHasProducts,
      currentPerPage: currentPerPage ?? this.currentPerPage,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    hasMore,
    isLoadingMore,
    nextCursor,
    currentSearch,
    currentHasProducts,
    currentPerPage,
  ];
}

class CategoryErrorState extends CategoryState {
  final String message;
  final CategoryStateType errorType;
  final List<CategoryEntity>? existingCategories;

  const CategoryErrorState(
    this.message, {
    this.errorType = CategoryStateType.categories,
    this.existingCategories,
  });

  @override
  List<Object?> get props => [message, errorType, existingCategories];
}

class CategoryActionSuccessState extends CategoryState {
  final String message;
  final CategoryActionType actionType;

  const CategoryActionSuccessState({
    required this.message,
    required this.actionType,
  });

  @override
  List<Object?> get props => [message, actionType];
}

enum CategoryStateType { categories, loadMore, delete }

enum CategoryActionType { delete }
