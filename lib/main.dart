// lib/main.dart
import 'package:flutter/material.dart';
import 'package:chitieuapp/screens/wrapper.dart'; // Import Wrapper

void main() {
  // Cần đảm bảo Flutter Widgets được khởi tạo trước khi dùng Secure Storage
  WidgetsFlutterBinding.ensureInitialized();
  // Không cần Firebase.initializeApp() trừ khi bạn dùng dịch vụ khác
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rolly App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const Wrapper(), // Bắt đầu từ Wrapper để kiểm tra trạng thái đăng nhập
    );
  }
}