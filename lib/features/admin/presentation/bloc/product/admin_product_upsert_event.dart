import 'package:equatable/equatable.dart';

abstract class AdminProductUpsertEvent extends Equatable {
  const AdminProductUpsertEvent();

  @override
  List<Object?> get props => [];
}

class CreateProductEvent extends AdminProductUpsertEvent {
  final Map<String, dynamic> productData;
  final List<String>? imagePaths;

  const CreateProductEvent({required this.productData, this.imagePaths});

  @override
  List<Object?> get props => [productData, imagePaths];
}

class UpdateProductEvent extends AdminProductUpsertEvent {
  final String id;
  final Map<String, dynamic> productData;
  final List<String>? imagePaths;
  final List<int>? deleteImageIds;

  const UpdateProductEvent({
    required this.id,
    required this.productData,
    this.imagePaths,
    this.deleteImageIds,
  });

  @override
  List<Object?> get props => [id, productData, imagePaths, deleteImageIds];
}

class ClearProductUpsertErrorEvent extends AdminProductUpsertEvent {}
