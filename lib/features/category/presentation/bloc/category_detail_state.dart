import 'package:equatable/equatable.dart';
import '../../domain/entities/category_detail_entity.dart';

abstract class CategoryDetailState extends Equatable {
  const CategoryDetailState();

  @override
  List<Object?> get props => [];
}

class CategoryDetailInitialState extends CategoryDetailState {}

class CategoryDetailLoadingState extends CategoryDetailState {
  final String slug;

  const CategoryDetailLoadingState({required this.slug});

  @override
  List<Object?> get props => [slug];
}

class CategoryDetailLoadedState extends CategoryDetailState {
  final CategoryDetailEntity categoryDetail;
  final bool hasMoreProducts;
  final bool isLoadingMoreProducts;

  const CategoryDetailLoadedState({
    required this.categoryDetail,
    this.hasMoreProducts = false,
    this.isLoadingMoreProducts = false,
  });

  CategoryDetailLoadedState copyWith({
    CategoryDetailEntity? categoryDetail,
    bool? hasMoreProducts,
    bool? isLoadingMoreProducts,
  }) {
    return CategoryDetailLoadedState(
      categoryDetail: categoryDetail ?? this.categoryDetail,
      hasMoreProducts: hasMoreProducts ?? this.hasMoreProducts,
      isLoadingMoreProducts:
          isLoadingMoreProducts ?? this.isLoadingMoreProducts,
    );
  }

  @override
  List<Object?> get props => [
    categoryDetail,
    hasMoreProducts,
    isLoadingMoreProducts,
  ];
}

class CategoryDetailErrorState extends CategoryDetailState {
  final String message;

  const CategoryDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
