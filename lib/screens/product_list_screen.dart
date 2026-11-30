// Màn hình danh sách sản phẩm với tìm kiếm, lọc danh mục và điều hướng.
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';
import 'product_card.dart';
import 'profile_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // Trạng thái nhập tìm kiếm, dữ liệu tải về và danh mục đang chọn.
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<Product> _allProducts = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategoryKey = 'cat_all';
  int _currentNavIndex = 0;

  // Ánh xạ mã danh mục sang nhãn tiếng Việt hiển thị trên bộ lọc.
  final Map<String, String> _categories = const {
    'cat_all': 'Tất cả',
    'cat_phone': 'Điện thoại',
    'cat_laptop': 'Laptop',
    'cat_watch': 'Đồng hồ',
    'cat_accessory': 'Phụ kiện',
  };

  @override
  void initState() {
    super.initState();
    // Tải danh sách sản phẩm và dữ liệu giỏ hàng khi màn hình được khởi tạo.
    _fetchProducts();
    _loadCartFromApi();
  }

  Future<void> _loadCartFromApi() async {
    try {
      await CartService.instance.fetchCart();
      if (mounted) setState(() {});
    } catch (_) {
      // Bỏ qua nếu chưa tải được giỏ hàng ban đầu để không chặn danh sách sản phẩm.
    }
  }

  /// Mở màn hình Giỏ hàng và cập nhật lại số lượng trên Badge khi quay về.
  Future<void> _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _fetchProducts() async {
    // Bật trạng thái tải và xóa lỗi cũ trước mỗi lần gọi API.
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Lưu kết quả API nếu màn hình vẫn còn được hiển thị.
      final products = await ApiService.instance.getProducts();
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      // Lưu lỗi để hiển thị thông báo và cho phép thử tải lại.
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Trả về sản phẩm khớp cả danh mục đang chọn và từ khóa tìm kiếm.
  List<Product> get _filteredProducts {
    return _allProducts.where((product) {
      final matchesCategory = _selectedCategoryKey == 'cat_all' ||
          product.category == _selectedCategoryKey;
      final query = _searchQuery.toLowerCase();
      final matchesSearch = product.name.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    // Giải phóng tài nguyên của ô tìm kiếm khi rời màn hình.
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Lấy thông tin chủ đề để điều chỉnh màu sắc giao diện.
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const brandBlue = Color(0xFF1E3A8A);
    final cartCount = CartService.instance.totalCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ShopEasy',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: brandBlue,
        foregroundColor: Colors.white,
        actions: [
          // Đưa tiêu điểm đến ô tìm kiếm trên danh sách.
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Tìm kiếm',
            onPressed: () => _searchFocusNode.requestFocus(),
          ),
          // Hiển thị số lượng thật từ CartService và mở CartScreen khi nhấn.
          IconButton(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            tooltip: 'Giỏ hàng',
            onPressed: _openCart,
          ),
          // Mở hồ sơ người dùng từ biểu tượng ở góc trên bên phải.
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 20,
                  color: brandBlue,
                ),
              ),
            ),
          ),
        ],
      ),
      // Hiển thị trạng thái tải, lỗi có thể thử lại, hoặc nội dung sản phẩm.
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Lỗi tải sản phẩm: $_errorMessage'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _fetchProducts,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Lọc sản phẩm trực tiếp theo nội dung nhập và cho phép xóa nhanh.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            decoration: InputDecoration(
                              hintText: 'Tìm sản phẩm...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade300,
                                ),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? theme.colorScheme.surfaceContainerHighest
                                  : Colors.grey.shade100,
                            ),
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                          ),
                        ),
                        // Bộ lọc danh mục cuộn ngang để phù hợp với màn hình hẹp.
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: _categories.entries.map((entry) {
                              final isSelected =
                                  _selectedCategoryKey == entry.key;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: FilterChip(
                                  label: Text(entry.value),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor: brandBlue,
                                  backgroundColor: isDark
                                      ? theme.colorScheme.surfaceContainerHigh
                                      : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  onSelected: (_) {
                                    setState(
                                        () => _selectedCategoryKey = entry.key);
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Hiển thị kết quả lọc dạng lưới hoặc thông báo nếu không có kết quả.
                        Expanded(
                          child: _filteredProducts.isEmpty
                              ? const Center(
                                  child: Text('Không tìm thấy sản phẩm'),
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final baseHeight =
                                        constraints.maxWidth > 550
                                            ? 345.0
                                            : 305.0;

                                    return GridView.builder(
                                      padding: const EdgeInsets.all(12),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisExtent: baseHeight,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                      ),
                                      itemCount: _filteredProducts.length,
                                      itemBuilder: (context, index) {
                                        return ProductCard(
                                          product: _filteredProducts[index],
                                          // Đồng bộ lại số đếm trên AppBar ngay khi thêm từ thẻ sản phẩm.
                                          onCartUpdated: () => setState(() {}),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        indicatorColor: brandBlue.withValues(alpha: 0.15),
        onDestinationSelected: (int index) async {
          // Mục hồ sơ mở màn hình riêng; các mục còn lại cập nhật tab đang chọn.
          if (index == 2) {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
            if (mounted) setState(() => _currentNavIndex = 0);
          } else {
            setState(() => _currentNavIndex = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: brandBlue),
            label: 'Sản phẩm',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite, color: brandBlue),
            label: 'Yêu thích',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: brandBlue),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}