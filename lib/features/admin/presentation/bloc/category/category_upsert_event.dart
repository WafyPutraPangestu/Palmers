import 'package:equatable/equatable.dart';

abstract class CategoryUpsertEvent extends Equatable {
  const CategoryUpsertEvent();

  @override
  List<Object?> get props => [];
}

class CreateCategoryEvent extends CategoryUpsertEvent {
  final Map<String, dynamic> categoryData;
  final String? imagePath;

  const CreateCategoryEvent({required this.categoryData, this.imagePath});

  @override
  List<Object?> get props => [categoryData, imagePath];
}

class UpdateCategoryEvent extends CategoryUpsertEvent {
  final int id;
  final Map<String, dynamic> categoryData;
  final String? imagePath;
  final bool deleteImage;

  const UpdateCategoryEvent({
    required this.id,
    required this.categoryData,
    this.imagePath,
    this.deleteImage = false,
  });

  @override
  List<Object?> get props => [id, categoryData, imagePath, deleteImage];
}

class ClearCategoryUpsertErrorEvent extends CategoryUpsertEvent {
  const ClearCategoryUpsertErrorEvent();
}
