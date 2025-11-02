import 'package:equatable/equatable.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_image_entity.dart';

class RatingEntity extends Equatable {
  final int id;
  final int rating;
  final String? review;
  final String formattedRating;
  final UserEntity? user;
  final List<RatingImageEntity> images;
  final ProductEntity? product;
  final int imagesCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RatingEntity({
    required this.id,
    required this.rating,
    this.review,
    required this.formattedRating,
    this.user,
    required this.images,
    required this.imagesCount,
    required this.createdAt,
    required this.updatedAt,
    required this.product,
  });

  @override
  List<Object?> get props => [
    id,
    rating,
    review,
    formattedRating,
    user,
    images,
    imagesCount,
    createdAt,
    updatedAt,
    product,
  ];
}
