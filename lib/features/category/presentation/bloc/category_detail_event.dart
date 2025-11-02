import 'package:equatable/equatable.dart';

abstract class CategoryDetailEvent extends Equatable {
  const CategoryDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoryDetailEvent extends CategoryDetailEvent {
  final String slug;
  final bool refresh;

  const LoadCategoryDetailEvent({required this.slug, this.refresh = false});

  @override
  List<Object?> get props => [slug, refresh];
}

class LoadMoreCategoryProductsEvent extends CategoryDetailEvent {
  final String slug;

  const LoadMoreCategoryProductsEvent({required this.slug});

  @override
  List<Object?> get props => [slug];
}

class RefreshCategoryDetailEvent extends CategoryDetailEvent {
  final String slug;

  const RefreshCategoryDetailEvent({required this.slug});

  @override
  List<Object?> get props => [slug];
}
