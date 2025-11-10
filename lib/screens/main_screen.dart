import 'package:flutter/material.dart';
import 'package:chitieuapp/models/user_model.dart';
import 'package:chitieuapp/services/auth_api_service.dart';
import 'package:chitieuapp/services/ai_chat_service.dart';
import 'package:chitieuapp/services/wallet_service.dart';
import 'package:chitieuapp/widgets/chat_bottom_sheet.dart';

// Import 4 file Tab mới của chúng ta
import 'package:chitieuapp/screens/tabs/home_tab.dart';
import 'package:chitieuapp/screens/tabs/transactions_tab.dart';
import 'package:chitieuapp/screens/tabs/tools_tab.dart';
import 'package:chitieuapp/screens/tabs/settings_tab.dart';

class MainScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onSignOut;
  const MainScreen({super.key, required this.user, required this.onSignOut});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Services (giữ nguyên)
  final _authService = AuthApiService();
  final _chatService = AIChatService();
  final _walletService = WalletService();

  // Trạng thái (giữ nguyên)
  Map<String, dynamic> _walletStats = {
    'balance': 0.0,
    'income': 0.0,
    'expense': 0.0,
  };

  // Trạng thái cho UI (giữ nguyên)
  int _selectedIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  // Hàm fetchStats (giữ nguyên)
  Future<void> _fetchStats() async {
    setState(() { _isLoading = true; });
    try {
      final stats = await _walletService.fetchWalletStats();
      setState(() {
        _walletStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _isLoading = false; });
      // Xử lý lỗi fetch stats nếu cần
    }
  }

  // Xử lý khi nhấn tab trên BottomNavBar (ĐÃ DỌN DẸP)
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Logic đăng xuất đã được chuyển sang SettingsTab
  }

  // Hàm mở cửa sổ Chat (giữ nguyên)
  void _openChatModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ChatBottomSheet(
          chatService: _chatService,
          userName: widget.user.displayName,
          onMessageSent: () {
            // Callback này sẽ fetch lại stats
            // và tự động cập nhật cho HomeTab
            _fetchStats();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // ⚠️ ĐỊNH NGHĨA DANH SÁCH CÁC TRANG (TABS) CỦA BẠN ⚠️
    // Chúng ta truyền dữ liệu và service cần thiết cho từng tab
    final List<Widget> _pages = [
      // Tab 0: Trang chủ
      HomeTab(
        user: widget.user,
        walletStats: _walletStats,
        isLoadingStats: _isLoading,
        walletService: _walletService,
      ),
      // Tab 1: Giao dịch
      const TransactionsTab(),

      // Tab 2: Công cụ
      const ToolsTab(),

      // Tab 3: Cài đặt
      SettingsTab(
        authService: _authService,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,

      // NÚT + (FLOATING ACTION BUTTON)
      // Nút này nằm ở MainScreen để nó hiển thị trên TẤT CẢ các tab
      floatingActionButton: FloatingActionButton(
        onPressed: _openChatModal, // GỌI HÀM MỞ CHAT
        backgroundColor: const Color(0xFF0D47A1),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),

      // THANH ĐIỀU HƯỚNG BÊN DƯỚI (giữ nguyên)
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Giao dịch'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart_outline), label: 'Công cụ ti...'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue.shade800,
        unselectedItemColor: Colors.grey.shade600,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        backgroundColor: Colors.white,
      ),

      // ⚠️ BODY MỚI (CHỈ CẦN 1 DÒNG) ⚠️
      // Hiển thị trang (tab) tương ứng với index đã chọn
      body: _pages[_selectedIndex],
    );
  }
}