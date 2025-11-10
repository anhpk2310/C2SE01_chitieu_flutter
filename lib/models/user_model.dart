// lib/models/user_model.dart
import 'dart:convert';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photo;
  final bool isProfileComplete;
  final String? profession;
  final String? usageReason;
  final String? token; // JWT token (chỉ có khi đăng nhập/tạo tài khoản)

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photo,
    required this.isProfileComplete,
    this.profession,
    this.usageReason,
    this.token,
  });

  // Factory để tạo UserModel từ response JSON Đăng nhập
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final userData = json['user'] as Map<String, dynamic>? ?? {};

    return UserModel(
      token: json['token'] as String?, // Lấy JWT Token
      id: userData['_id'] as String? ?? '',
      email: userData['email'] as String? ?? '',
      displayName: userData['displayName'] as String? ?? '',
      photo: userData['photo'] as String?,
      isProfileComplete: userData['isProfileComplete'] as bool? ?? false,
      profession: userData['profession'] as String?,
      usageReason: userData['usageReason'] as String?,
    );
  }

  // Factory để tạo UserModel từ dữ liệu profile JSON (sau khi gọi API getProfile)
  factory UserModel.fromProfileJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      photo: json['photo'] as String?,
      isProfileComplete: json['isProfileComplete'] as bool? ?? false,
      profession: json['profession'] as String?,
      usageReason: json['usageReason'] as String?,
    );
  }
}