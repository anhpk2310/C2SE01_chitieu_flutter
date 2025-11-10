import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; // Dùng để định dạng số và ngày

// 1. IMPORT ĐÚNG THEO TÊN PACKAGE 'chitieuapp' CỦA BẠN
import 'package:chitieuapp/models/budget_model.dart';
import 'package:chitieuapp/services/budget_service.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  _BudgetScreenState createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  // 2. SỬ DỤNG SERVICE BẠN ĐÃ TẠO
  final BudgetService _budgetService = BudgetService();
  bool _isLoading = true;

  // Controllers cho các trường chính
  late TextEditingController _incomeController;
  late TextEditingController _savingsTargetController;

  // Quản lý chi phí cố định
  List<FixedExpense> _fixedExpenses = [];
  final _expenseNameController = TextEditingController();
  final _expenseAmountController = TextEditingController();

  // Quản lý ngày
  DateTime? _savingsTargetDate;

  @override
  void initState() {
    super.initState();
    _incomeController = TextEditingController();
    _savingsTargetController = TextEditingController();
    _loadBudget(); // Tải dữ liệu cũ khi mở màn hình
  }

  // Tải ngân sách hiện có từ server
  Future<void> _loadBudget() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // 3. GỌI HÀM getBudget TỪ SERVICE
      final budget = await _budgetService.getBudget();
      if (budget != null) {
        // Điền dữ liệu đã lưu vào form
        _incomeController.text = budget.monthlyIncome.toStringAsFixed(0);
        _savingsTargetController.text =
            budget.savingsTargetAmount.toStringAsFixed(0);
        _savingsTargetDate = budget.savingsTargetDate;
        setState(() {
          _fixedExpenses = budget.fixedExpenses;
        });
      }
    } catch (e) {
      _showError('Không thể tải ngân sách: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Lưu ngân sách lên server
  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) {
      return; // Không hợp lệ, không lưu
    }

    // Ẩn bàn phím
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      // 4. GỌI HÀM createOrUpdateBudget TỪ SERVICE
      await _budgetService.createOrUpdateBudget(
        monthlyIncome: double.tryParse(_incomeController.text) ?? 0,
        fixedExpenses: _fixedExpenses,
        savingsTargetAmount:
        double.tryParse(_savingsTargetController.text) ?? 0,
        savingsTargetDate: _savingsTargetDate,
      );

      // Tải lại dữ liệu (để lấy các trường server tính)
      await _loadBudget();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã lưu ngân sách thành công!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _showError('Lỗi khi lưu ngân sách: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Hiển thị dialog chọn ngày
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _savingsTargetDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _savingsTargetDate) {
      setState(() {
        _savingsTargetDate = picked;
      });
    }
  }

  // Hàm thêm chi phí cố định
  void _addFixedExpense() {
    final name = _expenseNameController.text;
    final amount = double.tryParse(_expenseAmountController.text);

    if (name.isNotEmpty && amount != null && amount > 0) {
      setState(() {
        // 5. SỬ DỤNG MODEL BẠN ĐÃ TẠO
        _fixedExpenses.add(FixedExpense(name: name, amount: amount));
      });
      // Xóa text sau khi thêm
      _expenseNameController.clear();
      _expenseAmountController.clear();
      FocusScope.of(context).unfocus(); // Ẩn bàn phím
    }
  }

  // Hàm xóa chi phí cố định
  void _removeFixedExpense(int index) {
    setState(() {
      _fixedExpenses.removeAt(index);
    });
  }

  // Hàm tiện ích hiển thị lỗi
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _savingsTargetController.dispose();
    _expenseNameController.dispose();
    _expenseAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dùng 'vi_VN' để định dạng tiền tệ
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');

    return Scaffold(
      // AppBar này sẽ tự động có nút 'Back'
      appBar: AppBar(
        title: Text('Thiết lập Ngân sách'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            _buildSectionTitle('Thông tin cơ bản'),
            _buildTextField(
              controller: _incomeController,
              label: 'Thu nhập hàng tháng (VND)',
              icon: Icons.attach_money,
              isNumber: true,
            ),
            SizedBox(height: 16),
            _buildSectionTitle('Mục tiêu Tiết kiệm'),
            _buildTextField(
              controller: _savingsTargetController,
              label: 'Số tiền muốn tiết kiệm (VND)',
              icon: Icons.savings,
              isNumber: true,
            ),
            SizedBox(height: 16),
            _buildDatePicker(),
            SizedBox(height: 24),
            _buildSectionTitle('Chi phí cố định (Hàng tháng)'),
            _buildFixedExpenseList(currencyFormatter),
            SizedBox(height: 16),
            _buildAddExpenseForm(),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _saveBudget, // Chặn nhấn khi đang lưu
              icon: Icon(Icons.save),
              label: Text(_isLoading ? 'ĐANG LƯU...' : 'LƯU THAY ĐỔI'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- Các Widget con build UI (Tách ra cho sạch) ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
        fontSize: 16,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters:
      isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Vui lòng nhập thông tin';
        }
        return null;
      },
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade400),
      ),
      leading: Icon(Icons.calendar_today),
      title: Text(
        _savingsTargetDate == null
            ? 'Chọn ngày hoàn thành mục tiêu'
            : 'Hoàn thành vào: ${DateFormat('dd/MM/yyyy').format(_savingsTargetDate!)}',
      ),
      trailing: Icon(Icons.arrow_drop_down),
      onTap: () => _selectDate(context),
    );
  }

  Widget _buildFixedExpenseList(NumberFormat formatter) {
    if (_fixedExpenses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'Chưa có chi phí cố định nào.\n(ví dụ: Tiền nhà, Điện, Nước...)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true, // Để ListView nằm trong ListView
      physics: NeverScrollableScrollPhysics(),
      itemCount: _fixedExpenses.length,
      itemBuilder: (context, index) {
        final expense = _fixedExpenses[index];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(expense.name),
            subtitle: Text(formatter.format(expense.amount)), // Định dạng tiền
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _removeFixedExpense(index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddExpenseForm() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          TextField(
            controller: _expenseNameController,
            decoration: InputDecoration(
              labelText: 'Tên chi phí (ví dụ: Tiền nhà)',
            ),
          ),
          TextField(
            controller: _expenseAmountController,
            decoration: InputDecoration(
              labelText: 'Số tiền (VND)',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: _addFixedExpense,
            child: Text('Thêm chi phí'),
          ),
        ],
      ),
    );
  }
}