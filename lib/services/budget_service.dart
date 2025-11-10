import 'dart:convert';
import 'package:http/http.dart' as http;
// 1. IMPORT SECURE STORAGE
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:chitieuapp/models/budget_model.dart';

class BudgetService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/budget';
  // 2. KHỞI TẠO SECURE STORAGE
  final _storage = FlutterSecureStorage();

  // 3. SỬA LẠI HÀM _getToken
  Future<String?> _getToken() async {
    // 4. ĐỌC TỪ SECURE STORAGE VỚI KEY LÀ 'jwtToken'
    return await _storage.read(key: 'jwtToken');
  }

  // GET /api/budget
  Future<Budget?> getBudget() async {
    final token = await _getToken();
    if (token == null) {
      // 5. SỬA LẠI THÔNG BÁO LỖI CHO RÕ
      throw Exception('Chưa đăng nhập (Token not found in SecureStorage)');
    }

    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      if (response.body == 'null' || response.body.isEmpty) {
        return null;
      }
      return Budget.fromJson(response.body);
    } else {
      throw Exception('Lỗi khi tải ngân sách: ${response.statusCode}');
    }
  }

  // POST /api/budget
  Future<Budget> createOrUpdateBudget({
    required double monthlyIncome,
    required List<FixedExpense> fixedExpenses,
    required double savingsTargetAmount,
    required DateTime? savingsTargetDate,
  }) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('Chưa đăng nhập (Token not found in SecureStorage)');
    }

    // ... (Phần còn lại của hàm giữ nguyên)
    final List<Map<String, dynamic>> expensesMap =
    fixedExpenses.map((e) => e.toMap()).toList();

    final body = json.encode({
      'monthlyIncome': monthlyIncome,
      'fixedExpenses': expensesMap,
      'savingsTargetAmount': savingsTargetAmount,
      'savingsTargetDate': savingsTargetDate?.toIso8601String(),
    });

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );

    if (response.statusCode == 201) {
      return Budget.fromJson(response.body);
    } else {
      throw Exception('Lỗi khi lưu ngân sách: ${response.statusCode}');
    }
  }
}