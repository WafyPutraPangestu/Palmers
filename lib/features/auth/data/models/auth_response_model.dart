import 'package:palmers/features/auth/data/models/user_model.dart';

class AuthResponseModel {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;
  final String? tokenType;

  const AuthResponseModel({
    required this.success,
    required this.message,
    this.user,
    this.token,
    this.tokenType,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;

    return AuthResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: data != null && data['user'] != null
          ? UserModel.fromJson(data['user'])
          : null,
      token: data?['token'],
      tokenType: data?['token_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {'user': user?.toJson(), 'token': token, 'token_type': tokenType},
    };
  }
}
