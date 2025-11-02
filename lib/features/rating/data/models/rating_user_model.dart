import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_user_entity.dart';

class RatingUserModel extends RatingUserEntity {
  const RatingUserModel({required super.id, required super.name, super.avatar});

  factory RatingUserModel.fromJson(Map<String, dynamic> json) {
    return RatingUserModel(
      id: ProductDetailModel.parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
    );
  }

  RatingUserEntity toEntity() =>
      RatingUserEntity(id: id, name: name, avatar: avatar);
}
