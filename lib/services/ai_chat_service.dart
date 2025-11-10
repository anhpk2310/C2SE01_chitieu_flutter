// lib/services/ai_chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:chitieuapp/services/auth_api_service.dart';

class AIChatService {
  static const _baseUrl = 'http://10.0.2.2:8080/api';
  final AuthApiService _authService = AuthApiService();

  Future<String> sendMessage(String message) async {
    final token = await _authService.getJwtToken();
    if (token == null) {
      return "Lỗi: Bạn chưa đăng nhập. Vui lòng đăng nhập lại.";
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/ai/chat'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Gắn JWT token
        },
        body: jsonEncode({'message': message}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] as String? ?? "Không nhận được phản hồi từ AI.";
      } else {
        final errorData = jsonDecode(response.body);
        print('Lỗi gọi AI: ${errorData['message']}');
        return "Xin lỗi, có lỗi xảy ra khi kết nối với AI: ${errorData['message']}";
      }
    } catch (e) {
      print('Lỗi Network khi gửi tin nhắn: $e');
      return "Lỗi kết nối mạng. Vui lòng kiểm tra server Node.js.";
    }
  }
  Future<List<dynamic>> fetchTransactions() async {
    // 1. Lấy token
    final token = await _authService.getJwtToken();
    if (token == null) {
      throw Exception('Người dùng chưa đăng nhập');
    }

    try {
      // 2. Gọi http.get (thay vì _apiService.get)
      final response = await http.get(
        Uri.parse('$_baseUrl/transactions'), // API endpoint
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Gắn JWT token
        },
      );

      if (response.statusCode == 200) {
        // 3. Giải mã JSON
        // API trả về một List, nên chúng ta decode và ép kiểu
        final data = jsonDecode(response.body) as List<dynamic>;
        return data;
      } else {
        final errorData = jsonDecode(response.body);
        print('Lỗi tải giao dịch: ${errorData['message']}');
        throw Exception('Không thể tải lịch sử giao dịch: ${errorData['message']}');
      }
    } catch (e) {
      print('Lỗi Network khi tải giao dịch: $e');
      throw Exception('Lỗi kết nối mạng. Vui lòng kiểm tra server Node.js.');
    }
  }
}