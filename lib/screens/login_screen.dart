// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:chitieuapp/services/auth_api_service.dart';

class LoginScreen extends StatelessWidget {
  final VoidCallback onLoginSuccess;
  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  Widget build(BuildContext context) {
    final authService = AuthApiService();

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Chào mừng đến với Rolly App',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              icon: Image.asset('assets/google_logo.png', height: 24), // Thay bằng icon Google của bạn
              label: const Text('Đăng nhập bằng Google'),
              onPressed: () async {
                final user = await authService.signInWithGoogle();
                if (user != null) {
                  // Gọi hàm callback để Wrapper biết và làm mới trạng thái
                  onLoginSuccess();
                } else {
                  // Hiển thị thông báo lỗi
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đăng nhập thất bại!')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}