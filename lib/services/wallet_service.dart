import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class WalletService {
  // ⚠️ Dùng cùng URL đã sửa cho môi trường của bạn (VD: http://10.0.2.2:8080/api) ⚠️
  static const _baseUrl = 'http://10.0.2.2:8080/api';
  final _storage = FlutterSecureStorage();

  Future<String?> _getJwtToken() async {
    return await _storage.read(key: 'jwtToken');
  }

  Future<Map<String, dynamic>> fetchWalletStats() async {
    final token = await _getJwtToken();
    if (token == null) return {'balance': 0.0, 'income': 0.0, 'expense': 0.0};

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/wallet/stats'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'balance': (data['balance'] as num).toDouble(),
          'income': (data['income'] as num).toDouble(),
          'expense': (data['expense'] as num).toDouble(),
        };
      } else {
        print('WalletService: Lỗi lấy thống kê: ${response.statusCode}');
      }
    } catch (e) {
      print('WalletService: Lỗi kết nối mạng: $e');
    }
    return {'balance': 0.0, 'income': 0.0, 'expense': 0.0};
  }


  // ----------------------------------------------------
  // 👇 HÀM MỚI CHO BIỂU ĐỒ TRÒN 👇
  // ----------------------------------------------------
  Future<List<dynamic>> fetchWalletSummary(String type, String range) async {
    final token = await _getJwtToken();
    if (token == null) {
      throw Exception('Người dùng chưa đăng nhập');
    }

    try {
      // Xây dựng URL với query parameters
      final uri = Uri.parse('$_baseUrl/wallet/summary?type=$type&range=$range');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // API trả về một List: [ { "_id": "Ăn uống", "total": 500000 }, ... ]
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Không thể tải tóm tắt: ${errorData['message']}');
      }
    } catch (e) {
      print('Lỗi Network fetchWalletSummary: $e');
      throw Exception('Lỗi kết nối mạng (summary).');
    }
  }
}
