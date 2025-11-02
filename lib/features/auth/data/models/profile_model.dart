import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    super.avatar,
    super.avatarUrl,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: UserModel.parseIntSafely(json['id']) ?? 0,
      avatar: json['avatar']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      createdAt:
          UserModel.parseDateTimeSafely(json['created_at']) ?? DateTime.now(),
      updatedAt:
          UserModel.parseDateTimeSafely(json['updated_at']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'avatar': avatar,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ProfileEntity toEntity() => ProfileEntity(
    id: id,
    avatar: avatar,
    avatarUrl: avatarUrl,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
