// lib/services/auth_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:chitieuapp/models/user_model.dart';

class AuthApiService {
  // ⚠️ THAY THẾ URL NÀY BẰNG ĐỊA CHỈ BACKEND THỰC TẾ CỦA BẠN ⚠️
  static const _baseUrl = 'http://10.0.2.2:8080/api';

  final _googleSignIn = GoogleSignIn();
  final _storage = FlutterSecureStorage();

  // --- HÀM XÁC THỰC ---

  Future<UserModel?> signInWithGoogle() async {
    try {
      // 1. Lấy idToken từ Google
      final account = await _googleSignIn.signIn();
      if (account == null) return null;
      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) throw Exception("Could not retrieve ID Token.");

      // 2. Gửi idToken tới BE Node.js
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/google/mobile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idToken': idToken}),
      );

      if (response.statusCode == 200) {
        final data = UserModel.fromJson(jsonDecode(response.body));

        print('✅ JWT Token đã nhận (Tạm thời): ${data.token}');

        // 3. LƯU JWT VÀO SECURE STORAGE
        if (data.token != null) {
          await _storage.write(key: 'jwtToken', value: data.token);
        }
        return data;
      }
      return null;
    } catch (e) {
      print("Google Sign-in/Backend failed: $e");
      return null;
    }
  }

  // --- HÀM QUẢN LÝ TOKEN VÀ PROFILE ---

  Future<String?> getJwtToken() async {
    return await _storage.read(key: 'jwtToken');
  }

  // Lấy Profile người dùng (Dùng để kiểm tra trạng thái đăng nhập và cờ isProfileComplete)
  Future<UserModel?> getProfile() async {
    final token = await getJwtToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('$_baseUrl/auth/profile'),
      headers: {
        'Authorization': 'Bearer $token', // Đính kèm JWT
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return UserModel.fromProfileJson(json);
    }
    await signOut(); // Token hết hạn, xoá token đã lưu
    return null;
  }

  // Gửi yêu cầu cập nhật profile
  Future<bool> updateUserProfile(String displayName, String profession, String usageReason) async {
    final token = await getJwtToken();
    if (token == null) return false;

    final response = await http.put(
      Uri.parse('$_baseUrl/users/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'displayName': displayName,
        'profession': profession,
        'usageReason': usageReason,
      }),
    );

    return response.statusCode == 200;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _storage.delete(key: 'jwtToken'); // Xóa JWT đã lưu
  }
}