// lib/screens/profile_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:chitieuapp/models/user_model.dart';
import 'package:chitieuapp/services/auth_api_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onSetupComplete;
  const ProfileSetupScreen({super.key, required this.user, required this.onSetupComplete});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _authService = AuthApiService();
  final _professionController = TextEditingController();
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Điền dữ liệu displayName có sẵn từ Google vào form
    _professionController.text = widget.user.displayName;
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await _authService.updateUserProfile(
      widget.user.displayName, // Giữ nguyên displayName từ Google
      _professionController.text,
      _reasonController.text,
    );

    if (success) {
      widget.onSetupComplete(); // Yêu cầu Wrapper làm mới trạng thái
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật thất bại. Vui lòng thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hoàn tất Hồ sơ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Chào ${widget.user.displayName}!', style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 20),

              const Text('Nghề nghiệp của bạn là gì?'),
              TextFormField(
                controller: _professionController,
                decoration: const InputDecoration(labelText: 'Nghề nghiệp'),
                validator: (value) => value!.isEmpty ? 'Vui lòng nhập nghề nghiệp' : null,
              ),
              const SizedBox(height: 20),

              const Text('Lý do bạn muốn dùng ứng dụng Rolly?'),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(labelText: 'Lý do sử dụng'),
                validator: (value) => value!.isEmpty ? 'Vui lòng nhập lý do' : null,
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _submitProfile,
                child: const Text('Hoàn tất Thiết lập'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}