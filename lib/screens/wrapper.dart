// lib/screens/wrapper.dart
import 'package:chitieuapp/screens/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:chitieuapp/models/user_model.dart';
import 'package:chitieuapp/services/auth_api_service.dart';
import 'package:chitieuapp/screens/login_screen.dart';
import 'package:chitieuapp/screens/profile_setup_screen.dart';
import 'package:chitieuapp/screens/main_screen.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  final _authService = AuthApiService();

  // Hàm này được gọi khi cần làm mới trạng thái (sau đăng nhập, đăng xuất, cập nhật profile)
  void refreshUserStatus() {
    setState(() {
      // Đặt lại Future để FutureBuilder gọi lại hàm getProfile()
      // Đây là cách đơn giản để xử lý trạng thái
      _userFuture = _authService.getProfile();
    });
  }

  // Khởi tạo Future để FutureBuilder theo dõi
  late Future<UserModel?> _userFuture;

  @override
  void initState() {
    super.initState();
    // Khởi tạo lần đầu
    _userFuture = _authService.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Hiển thị Splash Screen hoặc loading indicator khi đang kiểm tra Token
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data;

        // 1. KHÔNG ĐĂNG NHẬP (Không có Token hoặc Token hết hạn)
        if (user == null) {
          // Truyền hàm refresh vào LoginScreen để khi đăng nhập xong, Wrapper sẽ được rebuild
          return LoginScreen(onLoginSuccess: refreshUserStatus);
        }

        // 2. ĐÃ ĐĂNG NHẬP NHƯNG CHƯA HOÀN TẤT PROFILE
        if (!user.isProfileComplete) {
          // Truyền hàm refresh vào ProfileSetupScreen để khi cập nhật xong, Wrapper sẽ được rebuild
          return ProfileSetupScreen(user: user, onSetupComplete: refreshUserStatus);
        }

        // 3. ĐÃ ĐĂNG NHẬP VÀ ĐÃ HOÀN TẤT PROFILE
        return MainScreen(user: user, onSignOut: refreshUserStatus);
      },
    );
  }
}