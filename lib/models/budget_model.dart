//models/budget_model
import 'dart:convert';

// Lớp con cho các chi phí cố định
class FixedExpense {
  final String name;
  final double amount;
  // Thêm 'id' để Flutter quản lý danh sách (tùy chọn nhưng nên có)
  final String? id; // Dùng _id từ MongoDB

  FixedExpense({
    required this.name,
    required this.amount,
    this.id,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      // Không cần gửi 'id' khi tạo mới
    };
  }

  factory FixedExpense.fromMap(Map<String, dynamic> map) {
    return FixedExpense(
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      id: map['_id'], // Lấy _id từ MongoDB
    );
  }

  factory FixedExpense.fromJson(String source) =>
      FixedExpense.fromMap(json.decode(source));
}

// Lớp chính cho Ngân sách
class Budget {
  final String id; // _id của Budget
  final String userId; // user ref
  final double monthlyIncome;
  final List<FixedExpense> fixedExpenses;
  final double savingsTargetAmount;
  final DateTime? savingsTargetDate;

  // Các trường được server tự động tính toán (để hiển thị)
  final double totalFixedExpenses;
  final double monthlySavingsGoal;
  final double discretionarySpendingLimit; // Hạn mức chi tiêu linh hoạt

  Budget({
    required this.id,
    required this.userId,
    required this.monthlyIncome,
    required this.fixedExpenses,
    required this.savingsTargetAmount,
    this.savingsTargetDate,
    required this.totalFixedExpenses,
    required this.monthlySavingsGoal,
    required this.discretionarySpendingLimit,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['_id'] ?? '',
      userId: map['user'] ?? '',
      monthlyIncome: (map['monthlyIncome'] ?? 0).toDouble(),
      fixedExpenses: List<FixedExpense>.from(
        (map['fixedExpenses'] ?? []).map((x) => FixedExpense.fromMap(x)),
      ),
      savingsTargetAmount: (map['savingsTargetAmount'] ?? 0).toDouble(),
      savingsTargetDate: map['savingsTargetDate'] != null
          ? DateTime.parse(map['savingsTargetDate'])
          : null,
      totalFixedExpenses: (map['totalFixedExpenses'] ?? 0).toDouble(),
      monthlySavingsGoal: (map['monthlySavingsGoal'] ?? 0).toDouble(),
      discretionarySpendingLimit:
      (map['discretionarySpendingLimit'] ?? 0).toDouble(),
    );
  }

  factory Budget.fromJson(String source) =>
      Budget.fromMap(json.decode(source));
}