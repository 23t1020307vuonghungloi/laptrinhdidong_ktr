import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Quản lý trạng thái kiểm tra hợp lệ của biểu mẫu.
  final _formKey = GlobalKey<FormState>();

  // Lưu nội dung email người dùng nhập và cung cấp cho bộ kiểm tra.
  final _emailController = TextEditingController();

  @override
  void dispose() {
    // Giải phóng controller khi đóng màn hình.
    _emailController.dispose();
    super.dispose();
  }

  // Gửi yêu cầu khôi phục nếu email vượt qua bước kiểm tra.
  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      // Thông báo kết quả và quay lại màn hình đăng nhập.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã gửi liên kết khôi phục!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Tiêu đề màn hình quên mật khẩu.
      appBar: AppBar(title: const Text('Quên mật khẩu')),
      // Bố cục biểu mẫu, tránh vùng khuyết màn hình và giữ khoảng cách lề.
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tiêu đề và hướng dẫn nhập email khôi phục.
                const Text(
                  'Khôi Phục Mật Khẩu',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Nhập email của bạn để nhận liên kết đặt lại mật khẩu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                // Ô nhập email; kiểm tra không để trống và đúng định dạng email.
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value)) {
                      return 'Email không hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                // Nút xác nhận, chỉ tiếp tục khi biểu mẫu hợp lệ.
                ElevatedButton(
                  onPressed: _handleResetPassword,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Gửi yêu cầu',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}