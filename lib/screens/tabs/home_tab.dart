import 'package:flutter/material.dart';
import 'package:chitieuapp/models/user_model.dart';
import 'package:chitieuapp/services/wallet_service.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeTab extends StatefulWidget {
  final Map<String, dynamic> walletStats;
  final UserModel user;
  final bool isLoadingStats;
  final WalletService walletService;

  const HomeTab({
    super.key,
    required this.walletStats,
    required this.user,
    required this.isLoadingStats,
    required this.walletService,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _selectedType = 'Expense';
  String _selectedRange = 'Month';
  late Future<List<dynamic>> _summaryFuture;

  final List<Color> _chartColors = [
    Colors.blue.shade400, Colors.green.shade400, Colors.orange.shade400, Colors.red.shade400, Colors.purple.shade400,
    Colors.teal.shade400, Colors.pink.shade300, Colors.amber.shade400, Colors.cyan.shade400, Colors.indigo.shade400,
  ];

  @override
  void initState() {
    super.initState();
    _fetchSummaryData();
  }

  void _fetchSummaryData() {
    setState(() {
      _summaryFuture = widget.walletService.fetchWalletSummary(
        _selectedType,
        _selectedRange,
      );
    });
  }

  void _onTypeSelected(String type) {
    if (type == _selectedType) return;
    setState(() {
      _selectedType = type;
    });
    _fetchSummaryData();
  }

  void _onRangeSelected(String range) {
    if (range == _selectedRange) return;
    setState(() {
      _selectedRange = range;
    });
    _fetchSummaryData();
  }

  String _formatCurrency(double amount) {
    if (amount == 0) return '0';
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    final String formattedIncome = _formatCurrency(widget.walletStats['income']);
    final String formattedExpense = _formatCurrency(widget.walletStats['expense']);
    final String formattedBalance = _formatCurrency(widget.walletStats['balance']);
    final double netChange = widget.walletStats['income'] - widget.walletStats['expense'];
    final String formattedNetChange = _formatCurrency(netChange);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 80.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. "Những cột mốc" & "Phân tích thêm"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTopChip('🏆 Những cột mốc', Colors.orange.shade100),
                _buildTopChip('📊 Phân tích thêm', Colors.blue.shade50),
              ],
            ),
            const SizedBox(height: 24),

            // 2. Bot Rolly (mô phỏng)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Image.asset('lib/assets/images/rolly.jpg', width: 60, height: 60),
                const SizedBox(width: 8),
                Expanded(
                  child:Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Text("Xin chào, ${widget.user.displayName}! 👋", style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Thẻ Ví
            Row(
              children: [
                Expanded(
                  child: _buildWalletCard('ví mặc định', formattedBalance, true),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildWalletCard('Ví mới', '+', false),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 4. Chọn tháng (Tạm thời giữ nguyên)
            Row(
              children: [
                const Text('Tháng 11 năm 2025', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Icon(Icons.calendar_today_outlined, color: Colors.grey.shade700)
              ],
            ),
            const SizedBox(height: 12),

            // 5. Thẻ "Thay đổi ròng"
            _buildNetChangeCard(formattedNetChange, formattedExpense, formattedIncome),

            const SizedBox(height: 24),

            // 6. Nút "Chi phí" / "Thu nhập"
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => _onTypeSelected('Expense'),
                  child: _buildFilterChip("Chi phí", _selectedType == 'Expense'),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => _onTypeSelected('Income'),
                  child: _buildFilterChip("Thu nhập", _selectedType == 'Income'),
                ),
              ],
            ),

            if (widget.isLoadingStats)
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Center(child: CircularProgressIndicator()),
              ),

            // -----------------------------------------
            // 👇 9. PHẦN BIỂU ĐỒ MỚI (ĐÃ CÓ CHÚ THÍCH) 👇
            // -----------------------------------------
            const SizedBox(height: 24),

            // Bộ lọc Ngày/Tháng/Năm
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () => _onRangeSelected('Day'),
                  child: _buildRangeChip('Ngày', _selectedRange == 'Day'),
                ),
                GestureDetector(
                  onTap: () => _onRangeSelected('Month'),
                  child: _buildRangeChip('Tháng', _selectedRange == 'Month'),
                ),
                GestureDetector(
                  onTap: () => _onRangeSelected('Year'),
                  child: _buildRangeChip('Năm', _selectedRange == 'Year'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Biểu đồ và Chú thích
            FutureBuilder<List<dynamic>>(
              future: _summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 300,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox(
                    height: 300,
                    child: Center(child: Text('Không có dữ liệu cho mục này.')),
                  );
                }

                final summaryData = snapshot.data!;

                // Trả về một CỘT chứa Biểu đồ VÀ Chú thích
                return Column(
                  children: [
                    // 1. Biểu đồ tròn
                    SizedBox(
                      height: 250, // Chiều cao cố định cho biểu đồ
                      child: _buildPieChart(summaryData),
                    ),
                    const SizedBox(height: 24),

                    // 2. Chú thích (Legend)
                    _buildLegend(summaryData),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------
  // 👇 10. HÀM MỚI ĐỂ VẼ BIỂU ĐỒ VÀ CHÚ THÍCH 👇
  // -----------------------------------------

  // Hàm build Biểu đồ
  Widget _buildPieChart(List<dynamic> data) {
    double totalValue = 0;
    final List<PieChartSectionData> sections = [];

    // Tính tổng
    for (var item in data) {
      totalValue += (item['total'] as num).toDouble();
    }

    // Tạo các lát
    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final double value = (item['total'] as num).toDouble();
      final double percentage = (totalValue > 0) ? (value / totalValue * 100) : 0;

      final section = PieChartSectionData(
        color: _chartColors[i % _chartColors.length],
        value: value,
        title: '${percentage.toStringAsFixed(0)}%', // Vẫn hiển thị % trên lát
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      );
      sections.add(section);
    }

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            // Xử lý khi nhấn vào
          },
        ),
      ),
    );
  }

  // **** HÀM MỚI ĐỂ TẠO CHÚ THÍCH (LEGEND) ****
  Widget _buildLegend(List<dynamic> data) {
    return Column(
      // Lấy dữ liệu, tạo danh sách các widget chú thích
      children: data.asMap().entries.map((entry) {
        int index = entry.key; // Lấy index để lấy màu
        dynamic item = entry.value; // Lấy data (ví dụ: { _id: "Ăn uống", total: 50000 })
        return _buildLegendItem(item, index);
      }).toList(),
    );
  }

  // **** HÀM MỚI ĐỂ TẠO 1 DÒNG CHÚ THÍCH ****
  Widget _buildLegendItem(dynamic item, int index) {
    final category = item['_id'] as String? ?? 'Khác';
    final double total = (item['total'] as num).toDouble();
    final color = _chartColors[index % _chartColors.length]; // Lấy màu tương ứng

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      child: Row(
        children: [
          // Ô màu
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),

          // Tên danh mục (Category)
          Expanded(
            child: Text(
              category,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),

          // Số tiền
          Text(
            '${_formatCurrency(total)}đ',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  // **** KẾT THÚC CÁC HÀM MỚI ****

  // Hàm build Chip lọc Ngày/Tháng/Năm
  Widget _buildRangeChip(String label, bool isSelected) {
    return Chip(
      label: Text(label),
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      backgroundColor: isSelected ? Colors.blue.shade700 : Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }


  // ----- CÁC WIDGET PHỤ (Giữ nguyên) -----
  Widget _buildTopChip(String label, Color color) {
    return Chip(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildWalletCard(String title, String amount, bool isSelected) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: isSelected ? Colors.teal.shade50 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        border: isSelected ? Border.all(color: Colors.teal, width: 2) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: (title == 'Ví mới')
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline, size: 30, color: Colors.black54),
              SizedBox(height: 4),
              Text('Ví mới', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
            ],
          ),
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                Icon(Icons.edit_outlined, color: Colors.grey.shade700, size: 20),
              ],
            ),
            Text('$amountđ', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
          ],
        ),
      ),
    );
  }

  Widget _buildNetChangeCard(String netChange, String expense, String income) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Thay đổi ròng', style: TextStyle(color: Colors.grey.shade800, fontSize: 16)),
              const SizedBox(width: 4),
              Icon(Icons.info_outline, color: Colors.grey.shade600, size: 18),
            ],
          ),
          Text('$netChangeđ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildIncomeExpenseBox('Chi phí', expense, Colors.red)),
              const SizedBox(width: 12),
              Expanded(child: _buildIncomeExpenseBox('Thu nhập', income, Colors.green)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseBox(String title, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          // ⚠️ DÒNG SỬA LỖI ĐÂY ⚠️
          Icon(title == 'Chi phí' ? Icons.arrow_downward : Icons.arrow_upward, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
              Text('$amountđ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Chip(
      label: Text(label),
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
      backgroundColor: isSelected ? Colors.teal : Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }
}