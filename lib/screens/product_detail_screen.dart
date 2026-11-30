import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';

/// Màn hình hiển thị thông tin chi tiết của một sản phẩm.
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _detailFuture;
  Product? _product;

  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  bool _isExpanded = false;
  bool _isAddingToCart = false;

  // Chỉ dùng User-Agent trên Android/iOS; trên Web trình duyệt cấm đặt header này.
  Map<String, String>? get _imageHeaders => kIsWeb
      ? null
      : const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
        };

  @override
  void initState() {
    super.initState();
    _loadProductDetail();
  }

  void _loadProductDetail() {
    _currentImageIndex = 0;
    _detailFuture =
        ApiService.instance.getProductDetail(widget.productId).then((product) {
      if (mounted) {
        setState(() => _product = product);
      }
      return product;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index, int totalImages) {
    if (totalImages <= 1) return;
    final targetIndex = index.clamp(0, totalImages - 1);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
      );
    } else {
      setState(() => _currentImageIndex = targetIndex);
    }
  }

  /// Lấy danh sách ảnh hợp lệ của sản phẩm.
  List<String> _resolveProductImages(Product product) {
    final rawList = (product.images != null && product.images!.isNotEmpty)
        ? product.images!
        : <String>[product.imageUrl];
    final cleaned = rawList.where((url) => url.trim().isNotEmpty).toList();
    return cleaned.isNotEmpty ? cleaned : <String>[product.imageUrl];
  }

  /// Chuẩn hóa nội dung mô tả đầy đủ (tự bổ sung thông tin bảo hành nếu mô tả ngắn).
  String _getFullDescription(Product product) {
    final desc = product.description.trim();
    const defaultPolicy = '''Bộ sản phẩm & Bảo hành:
- Tình trạng: Mới 100%, nguyên seal chính hãng
- Bảo hành chính hãng 12 tháng toàn quốc, lỗi 1 đổi 1 trong 30 ngày đầu
- Giao hàng toàn quốc, kiểm tra hàng trước khi thanh toán''';

    if (desc.isEmpty) {
      return '${product.name} chính hãng, thiết kế hiện đại, hiệu năng ổn định đáp ứng tốt nhu cầu học tập, làm việc và giải trí.\n\n$defaultPolicy';
    }
    if (desc.length < 160) {
      return '$desc\n\n$defaultPolicy';
    }
    return desc;
  }

  /// Định dạng từng dòng mô tả (in đậm các dòng tiêu đề mục kết thúc bằng dấu ":").
  Widget _buildFormattedDescription(String fullText) {
    if (!_isExpanded) {
      return Text(
        fullText,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 14,
          height: 1.55,
          color: Colors.black87,
        ),
      );
    }

    final lines = fullText.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) {
          return const SizedBox(height: 8);
        }

        final isSectionHeader = trimmed.endsWith(':') &&
            !trimmed.startsWith('•') &&
            !trimmed.startsWith('-');

        return Padding(
          padding: EdgeInsets.only(
            top: isSectionHeader ? 4 : 2,
            bottom: isSectionHeader ? 4 : 2,
          ),
          child: Text(
            trimmed,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              fontWeight: isSectionHeader ? FontWeight.bold : FontWeight.normal,
              color: isSectionHeader ? const Color(0xFF1E3A8A) : Colors.black87,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Gọi API thêm sản phẩm hiện tại vào giỏ hàng.
  Future<void> _handleAddToCart({required bool goToCartImmediately}) async {
    if (_product == null || _isAddingToCart) return;

    setState(() => _isAddingToCart = true);
    try {
      await CartService.instance.addToCart(_product!);
      if (!mounted) return;
      setState(() => _isAddingToCart = false);

      if (goToCartImmediately) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
        if (mounted) setState(() {});
      } else {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã thêm "${_product!.name}" vào giỏ hàng'),
            action: SnackBarAction(
              label: 'Xem giỏ',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
                if (mounted) setState(() {});
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAddingToCart = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi thêm giỏ hàng: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const brandBlue = Color(0xFF1E3A8A);

    return Scaffold(
      body: FutureBuilder<Product>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Lỗi tải chi tiết: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Quay lại'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                _loadProductDetail();
                              });
                            },
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final product = snapshot.data!;
          final images = _resolveProductImages(product);
          final safeIndex = _currentImageIndex.clamp(0, images.length - 1);
          final fullDescription = _getFullDescription(product);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: brandBlue,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Bộ sưu tập ảnh chính cho phép vuốt cảm ứng hoặc kéo chuột
                      Positioned.fill(
                        child: Container(
                          color: Colors.white,
                          child: ScrollConfiguration(
                            behavior: ScrollConfiguration.of(context).copyWith(
                              dragDevices: {
                                PointerDeviceKind.touch,
                                PointerDeviceKind.mouse,
                                PointerDeviceKind.trackpad,
                              },
                            ),
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: images.length,
                              onPageChanged: (idx) {
                                setState(() => _currentImageIndex = idx);
                              },
                              itemBuilder: (_, idx) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    56,
                                    24,
                                    32,
                                  ),
                                  child: Image.network(
                                    images[idx],
                                    fit: BoxFit.contain,
                                    headers: _imageHeaders,
                                    errorBuilder: (_, __, ___) =>
                                        Image.network(
                                      product.imageUrl,
                                      fit: BoxFit.contain,
                                      headers: _imageHeaders,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.image,
                                        size: 80,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      // Nút chuyển ảnh trái
                      if (images.length > 1 && safeIndex > 0)
                        Positioned(
                          left: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _CircleOverlayButton(
                              icon: Icons.chevron_left,
                              onTap: () =>
                                  _goToPage(safeIndex - 1, images.length),
                            ),
                          ),
                        ),

                      // Nút chuyển ảnh phải
                      if (images.length > 1 && safeIndex < images.length - 1)
                        Positioned(
                          right: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _CircleOverlayButton(
                              icon: Icons.chevron_right,
                              onTap: () =>
                                  _goToPage(safeIndex + 1, images.length),
                            ),
                          ),
                        ),

                      // Chấm tròn chỉ báo vị trí ảnh
                      if (images.length > 1)
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(images.length, (idx) {
                              final active = idx == safeIndex;
                              return MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => _goToPage(idx, images.length),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    width: active ? 10 : 7,
                                    height: active ? 10 : 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active
                                          ? brandBlue
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),

                      // Chỉ báo số thứ tự ảnh (ví dụ: 1/3)
                      if (images.length > 1)
                        Positioned(
                          right: 14,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${safeIndex + 1}/${images.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      // Nút quay lại ở góc trên bên trái
                      Positioned(
                        top: 0,
                        left: 0,
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: _CircleOverlayButton(
                              icon: Icons.arrow_back_ios_new,
                              onTap: () => Navigator.pop(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hàng ảnh thu nhỏ (thumbnail) để bấm chọn nhanh từng ảnh
                      if (images.isNotEmpty) ...[
                        SizedBox(
                          height: 68,
                          child: ScrollConfiguration(
                            behavior: ScrollConfiguration.of(context).copyWith(
                              dragDevices: {
                                PointerDeviceKind.touch,
                                PointerDeviceKind.mouse,
                                PointerDeviceKind.trackpad,
                              },
                            ),
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: images.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, idx) {
                                final isSelected = idx == safeIndex;
                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () => _goToPage(idx, images.length),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: 68,
                                      height: 68,
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected
                                              ? brandBlue
                                              : Colors.grey.shade300,
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: Image.network(
                                        images[idx],
                                        fit: BoxFit.contain,
                                        headers: _imageHeaders,
                                        errorBuilder: (_, __, ___) =>
                                            Image.network(
                                          product.imageUrl,
                                          fit: BoxFit.contain,
                                          headers: _imageHeaders,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.image,
                                            size: 24,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (_) => const Icon(
                              Icons.star,
                              size: 18,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${product.rating} · ${product.reviewCount} đánh giá',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            product.price,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            product.originalPrice,
                            style: const TextStyle(
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              product.discount,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),

                      // Khối Mô tả chi tiết + Xem thêm / Thu gọn
                      const Text(
                        'Mô tả sản phẩm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeInOut,
                              alignment: Alignment.topCenter,
                              child:
                                  _buildFormattedDescription(fullDescription),
                            ),
                            const SizedBox(height: 6),
                            Center(
                              child: TextButton.icon(
                                onPressed: () =>
                                    setState(() => _isExpanded = !_isExpanded),
                                style: TextButton.styleFrom(
                                  foregroundColor: brandBlue,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                ),
                                icon: Icon(
                                  _isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                ),
                                label: Text(
                                  _isExpanded ? 'Thu gọn' : 'Xem thêm',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: (_product == null || _isAddingToCart)
                      ? null
                      : () => _handleAddToCart(goToCartImmediately: false),
                  child: const Text('Thêm vào giỏ'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: (_product == null || _isAddingToCart)
                      ? null
                      : () => _handleAddToCart(goToCartImmediately: true),
                  child: _isAddingToCart
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Mua ngay'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nút tròn dùng chung cho các thao tác nằm phủ trên ảnh sản phẩm.
class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleOverlayButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.grey.shade200.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }
}