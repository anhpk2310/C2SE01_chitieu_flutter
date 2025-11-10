import 'package:flutter/material.dart';
// Sửa 'ai_chat_service.dart' thành file service của bạn
import 'package:chitieuapp/services/ai_chat_service.dart';
import 'package:intl/intl.dart';

class TransactionsTab extends StatefulWidget {
  const TransactionsTab({super.key});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  // Sửa AIChatService() thành tên Service của bạn
  final AIChatService _apiService = AIChatService();
  late Future<List<dynamic>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    // Gọi API ngay khi màn hình được tải
    _transactionsFuture = _apiService.fetchTransactions();
  }

  // Hàm làm mới
  Future<void> _refreshTransactions() async {
    setState(() {
      _transactionsFuture = _apiService.fetchTransactions();
    });
  }

  // Hàm format tiền
  String _formatCurrency(double amount) {
    if (amount == 0) return '0';
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  // Hàm format ngày tháng
  String _formatDate(String isoDate) {
    try {
      final DateTime date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return 'Ngày không hợp lệ';
    }
  }

  // Hàm lấy Icon
  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'ăn uống': return Icons.fastfood_outlined;
      case 'lương': return Icons.business_center_outlined;
      case 'di chuyển': return Icons.directions_car_outlined;
      case 'mua sắm': return Icons.shopping_bag_outlined;
      default: return Icons.receipt_long_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử giao dịch'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      // Thêm RefreshIndicator để kéo làm mới
      body: RefreshIndicator(
        onRefresh: _refreshTransactions,
        child: FutureBuilder<List<dynamic>>(
          future: _transactionsFuture,
          builder: (context, snapshot) {
            // 1. Đang tải
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // 2. Có lỗi
            if (snapshot.hasError) {
              return Center(child: Text('Lỗi: ${snapshot.error}'));
            }
            // 3. Không có dữ liệu
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Bạn chưa có giao dịch nào.'));
            }
            // 4. Có dữ liệu
            final transactions = snapshot.data!;

            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final bool isExpense = transaction['type'] == 'Expense';
                final double amount = (transaction['amount'] as num).toDouble();
                final String category = transaction['category'] ?? 'Khác';
                final Color color = isExpense ? Colors.red : Colors.green;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.1),
                      child: Icon(_getIconForCategory(category), color: color, size: 24),
                    ),
                    title: Text(
                      category,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      transaction['description'] ?? 'Không có mô tả',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isExpense ? '-' : '+'}${_formatCurrency(amount)}đ',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(transaction['date']),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}