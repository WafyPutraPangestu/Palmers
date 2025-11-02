// lib/features/auth/data/models/user_model.dart
import 'package:palmers/features/auth/data/models/profile_model.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';
import 'package:palmers/core/enums/user_role.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.emailVerifiedAt,
    required super.hasPassword,
    required super.hasSocialLogin,
    super.socialProvider,
    super.profile,
    required super.createdAt,
    required super.updatedAt,
    super.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: UserRole.fromString(json['role']?.toString()),
      emailVerifiedAt: parseDateTimeSafely(json['email_verified_at']),
      hasPassword: json['has_password'] ?? false,
      hasSocialLogin: json['has_social_login'] ?? false,
      socialProvider: json['social_provider']?.toString(),
      profile: json['profile'] != null
          ? ProfileModel.fromJson(json['profile'])
          : null,
      createdAt: parseDateTimeSafely(json['created_at']) ?? DateTime.now(),
      updatedAt: parseDateTimeSafely(json['updated_at']) ?? DateTime.now(),
      token: json['token']?.toString(),
    );
  }

  static int? parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static DateTime? parseDateTimeSafely(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.value,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'has_password': hasPassword,
      'has_social_login': hasSocialLogin,
      'social_provider': socialProvider,
      'profile': profile != null ? (profile as ProfileModel).toJson() : null,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'token': token,
    };
  }

  UserEntity toEntity() => UserEntity(
    id: id,
    name: name,
    email: email,
    role: role,
    emailVerifiedAt: emailVerifiedAt,
    hasPassword: hasPassword,
    hasSocialLogin: hasSocialLogin,
    socialProvider: socialProvider,
    profile: profile,
    createdAt: createdAt,
    updatedAt: updatedAt,
    token: token,
  );
}
