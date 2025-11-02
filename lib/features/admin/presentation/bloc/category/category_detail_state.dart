import 'package:equatable/equatable.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';

abstract class CategoryDetailState extends Equatable {
  const CategoryDetailState();

  @override
  List<Object?> get props => [];
}

class CategoryDetailInitialState extends CategoryDetailState {}

class CategoryDetailLoadingState extends CategoryDetailState {
  final int id;

  const CategoryDetailLoadingState({required this.id});

  @override
  List<Object?> get props => [id];
}

class CategoryDetailLoadedState extends CategoryDetailState {
  final CategoryDetailEntity categoryDetail;

  const CategoryDetailLoadedState({required this.categoryDetail});

  CategoryDetailLoadedState copyWith({CategoryDetailEntity? categoryDetail}) {
    return CategoryDetailLoadedState(
      categoryDetail: categoryDetail ?? this.categoryDetail,
    );
  }

  @override
  List<Object?> get props => [categoryDetail];
}

class CategoryDetailErrorState extends CategoryDetailState {
  final String message;

  const CategoryDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
