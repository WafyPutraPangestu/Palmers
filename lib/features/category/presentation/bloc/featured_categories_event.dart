import 'package:equatable/equatable.dart';

abstract class FeaturedCategoriesEvent extends Equatable {
  const FeaturedCategoriesEvent();

  @override
  List<Object?> get props => [];
}

class LoadFeaturedCategoriesEvent extends FeaturedCategoriesEvent {
  final int limit;
  final bool forceRefresh;

  const LoadFeaturedCategoriesEvent({
    this.limit = 8,
    this.forceRefresh = false,
  });

  @override
  List<Object?> get props => [limit, forceRefresh];
}

class RefreshFeaturedCategoriesEvent extends FeaturedCategoriesEvent {
  final int limit;

  const RefreshFeaturedCategoriesEvent({this.limit = 8});

  @override
  List<Object?> get props => [limit];
}
