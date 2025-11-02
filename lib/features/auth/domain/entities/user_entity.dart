// lib/features/auth/domain/entities/user_entity.dart
import 'package:equatable/equatable.dart';
import 'package:palmers/core/enums/user_role.dart';

class UserEntity extends Equatable {
  final int id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime? emailVerifiedAt;
  final bool hasPassword;
  final bool hasSocialLogin;
  final String? socialProvider;
  final ProfileEntity? profile;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? token;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.emailVerifiedAt,
    required this.hasPassword,
    required this.hasSocialLogin,
    this.socialProvider,
    this.profile,
    required this.createdAt,
    required this.updatedAt,
    this.token,
  });

  bool get isEmailVerified => emailVerifiedAt != null;
  bool get isAdmin => role.isAdmin;
  bool get isUser => role.isUser;

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    role,
    emailVerifiedAt,
    hasPassword,
    hasSocialLogin,
    socialProvider,
    profile,
    createdAt,
    updatedAt,
    token,
  ];
}

class ProfileEntity extends Equatable {
  final int id;
  final String? avatar;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileEntity({
    required this.id,
    this.avatar,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, avatar, avatarUrl, createdAt, updatedAt];
}
