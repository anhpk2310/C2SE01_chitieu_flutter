// lib/widgets/chat_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:chitieuapp/services/ai_chat_service.dart'; // Import service chat

// Một class đơn giản để chứa dữ liệu tin nhắn
class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatBottomSheet extends StatefulWidget {
  final AIChatService chatService;
  final VoidCallback onMessageSent; // Callback để báo cho Home Screen cập nhật
  final String userName;

  const ChatBottomSheet({
    super.key,
    required this.chatService,
    required this.onMessageSent,
    required this.userName,
  });

  @override
  State<ChatBottomSheet> createState() => _ChatBottomSheetState();
}

class _ChatBottomSheetState extends State<ChatBottomSheet> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Thêm tin nhắn chào mừng mặc định
    _messages.add(ChatMessage(
      text: "Chào $widget.userName! Bạn muốn ghi lại chi tiêu hay hỏi gì?",
      isUser: false,
    ));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Tự động cuộn xuống tin nhắn mới nhất
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // HÀM GỬI TIN NHẮN (LOGIC TỪ CODE CŨ CỦA BẠN)
  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    // 1. Thêm tin nhắn của người dùng vào UI
    setState(() {
      _messages.add(ChatMessage(text: messageText, isUser: true));
      _isLoading = true; // Bật indicator "đang gõ..."
    });
    _messageController.clear();
    _scrollToBottom();

    // 2. GỌI API
    try {
      final response = await widget.chatService.sendMessage(messageText);
      // Ghi lại tin nhắn của Rolly và cập nhật trạng thái
      setState(() {
        _messages.add(ChatMessage(text: response, isUser: false));
        _isLoading = false;
      });
      // 3. BÁO CHO HOME SCREEN CẬP NHẬT STATS
      widget.onMessageSent();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(text: 'Xin lỗi, có lỗi xảy ra: $e', isUser: false));
        _isLoading = false;
      });
    }

    _scrollToBottom(); // Cuộn xuống sau khi có phản hồi
  }

  @override
  Widget build(BuildContext context) {
    // Container này giúp modal chiếm 85% chiều cao và tự co lại khi có bàn phím
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header của modal
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Chat với Rolly 🤖",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.of(context).pop(), // Nút đóng
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Danh sách tin nhắn (Lấy từ code cũ của bạn)
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return _buildTypingIndicator(); // "Đang gõ..."
                  }
                  final message = _messages[index];
                  final isUser = message.isUser;
                  return _buildMessageBubble(isUser, message.text);
                },
              ),
            ),

            // Thanh nhập liệu (Lấy từ code cũ của bạn)
            Padding(
              padding: const EdgeInsets.all(8.0).copyWith(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Nhập chi tiêu (ví dụ: Ăn phở 50k)...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25.0),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      onSubmitted: _isLoading ? null : (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    onPressed: _isLoading ? null : _sendMessage,
                    mini: true,
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị "..." khi bot đang xử lý
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: const Text("Rolly đang nghĩ...", style: TextStyle(fontStyle: FontStyle.italic)),
      ),
    );
  }

  // Bong bóng chat
  Widget _buildMessageBubble(bool isUser, String message) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue.shade600 : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(16),
          ),
        ),
        child: Text(
          message,
          style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 16),
        ),
      ),
    );
  }
}