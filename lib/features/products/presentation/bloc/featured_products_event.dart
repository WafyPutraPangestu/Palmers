import 'package:equatable/equatable.dart';

abstract class FeaturedProductsEvent extends Equatable {
  const FeaturedProductsEvent();

  @override
  List<Object?> get props => [];
}

class LoadFeaturedProductsEvent extends FeaturedProductsEvent {
  final bool refresh;
  final int limit;

  const LoadFeaturedProductsEvent({this.refresh = false, this.limit = 8});

  @override
  List<Object?> get props => [refresh, limit];
}

class RefreshFeaturedProductsEvent extends FeaturedProductsEvent {
  final int limit;

  const RefreshFeaturedProductsEvent({this.limit = 8});

  @override
  List<Object?> get props => [limit];
}
