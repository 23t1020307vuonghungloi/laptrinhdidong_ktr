// Màn hình hồ sơ hiển thị thông tin người dùng và hỗ trợ đăng xuất.
// VÙNG 1: IMPORT THƯ VIỆN VÀ CÁC FILE LIÊN QUAN

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

// VÙNG 2: KHỞI TẠO STATEFUL WIDGET MÀN HÌNH HỒ SƠ

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // VÙNG 3: KHAI BÁO FUTURE DỮ LIỆU HỒ SƠ

  late Future<Map<String, dynamic>?> _profileFuture;

  // Tải thông tin hồ sơ khi màn hình được khởi tạo.
  @override
  void initState() {
    super.initState();
    _profileFuture = ApiService.instance.getProfile();
  }

  // VÙNG 4: XỬ LÝ ĐĂNG XUẤT VÀ ĐIỀU HƯỚNG VỀ MÀN HÌNH ĐĂNG NHẬP

  void _goToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _logout() {
    ApiService.instance.logout();
    // Xóa lịch sử điều hướng để không thể quay lại màn hình đã đăng nhập.
    _goToLogin();
  }

  // VÙNG 5: XÂY DỰNG GIAO DIỆN MÀN HÌNH HỒ SƠ

  @override
  Widget build(BuildContext context) {
    const brandBlue = Color(0xFF1E3A8A);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        backgroundColor: brandBlue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          // Hiển thị vòng tải trong khi chờ API trả về hồ sơ.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Hiển thị thông báo kèm nút chuyển nhanh sang màn hình Đăng nhập.
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 52,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bạn chưa đăng nhập hoặc phiên làm việc đã hết hạn',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: brandBlue,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _goToLogin,
                      icon: const Icon(Icons.login),
                      label: const Text('Đăng nhập ngay'),
                    ),
                  ],
                ),
              ),
            );
          }

          final user = snapshot.data!;

          // Lấy động thông tin tài khoản vừa đăng nhập từ API.
          final firstName = user['firstName']?.toString() ?? '';
          final lastName = user['lastName']?.toString() ?? '';
          final apiFullName = '$firstName $lastName'.trim();
          final fullName =
              apiFullName.isNotEmpty ? apiFullName : 'Vương Hưng Lợi';
          final jobTitle = user['role']?.toString() ?? 'Sinh viên';
          final email =
              user['email']?.toString() ?? 'vuonghungloi054@gmail.com';
          final phone = user['phone']?.toString() ?? '';
          final avatarUrl = user['image']?.toString() ?? '';

          // 5.1. THẺ THÔNG TIN CƠ BẢN, ẢNH ĐẠI DIỆN VÀ THỐNG KÊ
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 3,//tạo bóng đổ
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Tạo phần nền và ảnh đại diện nổi trên thẻ hồ sơ.
                          Container(
                            height: 120,
                            width: double.infinity,
                            color: brandBlue.withValues(alpha: 0.15),
                          ),
                          Positioned(
                            bottom: -44,
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 43,
                                backgroundColor: brandBlue,
                                backgroundImage: avatarUrl.isNotEmpty
                                    ? NetworkImage(avatarUrl)
                                    : null,
                                child: avatarUrl.isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 42,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 52),
                      // Tên, chức danh và các chỉ số hồ sơ.
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        jobTitle,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Divider(height: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: const [
                            Expanded(
                              child: _StatColumn(
                                value: '128',
                                label: 'Bài viết',
                              ),
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '14.2K',
                                label: 'Người theo dõi',
                              ),
                            ),
                            Expanded(
                              child: _StatColumn(
                                value: '356',
                                label: 'Đang theo dõi',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Các thao tác theo dõi và nhắn tin.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: brandBlue,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {},
                                child: const Text('Theo dõi'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {},
                                child: const Text('Nhắn tin'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Hiển thị mã người dùng, email và số điện thoại từ API.
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('ID người dùng'),
                        subtitle: Text('#${user['id'] ?? ''}'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(email),
                      ),
                      if (phone.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Số điện thoại'),
                          subtitle: Text(phone),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Nút kết thúc phiên hiện tại và quay về màn hình đăng nhập.
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Đăng xuất'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// VÙNG 6: WIDGET HIỂN THỊ MỘT CỘT THỐNG KÊ HỒ SƠ

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    // Hiển thị giá trị thống kê và nhãn tương ứng theo chiều dọc.
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}