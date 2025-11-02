import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

abstract class AdminProductDetailState extends Equatable {
  const AdminProductDetailState();

  @override
  List<Object?> get props => [];
}

class AdminProductDetailInitialState extends AdminProductDetailState {}

class AdminProductDetailLoadingState extends AdminProductDetailState {}

class AdminProductDetailLoadedState extends AdminProductDetailState {
  final ProductDetailEntity productDetail;

  const AdminProductDetailLoadedState({required this.productDetail});

  @override
  List<Object> get props => [productDetail];
}

class AdminProductDetailErrorState extends AdminProductDetailState {
  final String message;

  const AdminProductDetailErrorState(this.message);

  @override
  List<Object> get props => [message];
}
