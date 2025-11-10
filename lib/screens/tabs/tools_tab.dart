import 'package:flutter/material.dart';

// 1. IMPORT MÀN HÌNH (budget_screen) ĐỂ MỞ NÓ LÊN
// Giả sử bạn lưu file budget_screen.dart (màn hình UI)
// vào thư mục 'lib/screens/tabs/'
import 'package:chitieuapp/screens/tabs/tabs_tool//budget_screen.dart';

class ToolsTab extends StatelessWidget {
  const ToolsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Công cụ'),
        automaticallyImplyLeading: false,
      ),

      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        children: [

          Card(
            child: ListTile(
              leading: Icon(
                Icons.account_balance_wallet_outlined,
                color: Theme.of(context).primaryColor,
              ),
              title: Text(
                'Thiết lập Ngân sách',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Đặt mục tiêu thu nhập và tiết kiệm'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),

              // 2. HÀNH ĐỘNG KHI NHẤN VÀO
              onTap: () {
                Navigator.push(
                  context,
                  // 3. MỞ 'BudgetScreen'
                  MaterialPageRoute(builder: (context) => BudgetScreen()),
                );
              },
            ),
          ),

          // (Bạn có thể thêm các Card/ListTile khác ở đây)

        ],
      ),
    );
  }
}