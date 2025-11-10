import 'package:flutter/material.dart';
import 'package:chitieuapp/services/auth_api_service.dart';

class SettingsTab extends StatelessWidget {
  final AuthApiService authService;
  final VoidCallback onSignOut;

  const SettingsTab({
    super.key,
    required this.authService,
    required this.onSignOut,
  });

  // Hàm xử lý đăng xuất (đã chuyển từ home_chat_screen)
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop(); // Đóng dialog
              await authService.signOut(); // Gọi service
              onSignOut(); // Báo cho cha (main_screen) biết
            },
            child: const Text('OK', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Đăng xuất'),
              onTap: () => _showSignOutDialog(context), // Gọi hàm đăng xuất
            ),
            // Thêm các cài đặt khác ở đây (ví dụ: Chỉnh sửa Profile...)
          ],
        ),
      ),
    );
  }
}