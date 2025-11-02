import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';

abstract class FeaturedCategoriesState extends Equatable {
  const FeaturedCategoriesState();

  @override
  List<Object?> get props => [];
}

class FeaturedCategoriesInitialState extends FeaturedCategoriesState {}

class FeaturedCategoriesLoadingState extends FeaturedCategoriesState {}

class FeaturedCategoriesLoadedState extends FeaturedCategoriesState {
  final List<CategoryEntity> categories;

  const FeaturedCategoriesLoadedState(this.categories);

  @override
  List<Object?> get props => [categories];
}

class FeaturedCategoriesErrorState extends FeaturedCategoriesState {
  final String message;

  const FeaturedCategoriesErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
