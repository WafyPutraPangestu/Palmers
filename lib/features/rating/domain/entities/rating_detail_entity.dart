import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_image_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_product_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_user_entity.dart';

class RatingDetailEntity extends Equatable {
  final int id;
  final int rating;
  final String? review;
  final String formattedRating;
  final RatingUserEntity user;
  final RatingProductEntity product;
  final List<RatingImageEntity> images;
  final int imagesCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RatingDetailEntity({
    required this.id,
    required this.rating,
    this.review,
    required this.formattedRating,
    required this.user,
    required this.product,
    required this.images,
    required this.imagesCount,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    rating,
    review,
    formattedRating,
    user,
    product,
    images,
    imagesCount,
    createdAt,
    updatedAt,
  ];
}
