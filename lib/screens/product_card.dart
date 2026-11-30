// Thẻ sản phẩm hiển thị thông tin cơ bản và hỗ trợ xem chi tiết, yêu thích, thêm giỏ hàng.
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onCartUpdated;

  const ProductCard({
    super.key,
    required this.product,
    this.onCartUpdated,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  // Lưu trạng thái yêu thích và trạng thái đang thêm vào giỏ hàng.
  bool _isFavorite = false;
  bool _isAdding = false;

  /// Gọi API thêm sản phẩm vào giỏ hàng và đồng bộ lại số lượng hiển thị.
  Future<void> _handleAddToCart() async {
    if (_isAdding) return;

    final product = widget.product;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isAdding = true);
    try {
      await CartService.instance.addToCart(product);
      widget.onCartUpdated?.call();

      if (!mounted) return;
      setState(() => _isAdding = false);

      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Đã thêm "${product.name}" vào giỏ hàng'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Xem giỏ',
            onPressed: () async {
              await navigator.push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
              widget.onCartUpdated?.call();
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAdding = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Lỗi thêm vào giỏ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chọn màu theo chủ đề hiện tại và lấy dữ liệu sản phẩm cần hiển thị.
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        isDark ? theme.colorScheme.primary : const Color(0xFF1E3A8A);
    final subTextColor = theme.colorScheme.onSurfaceVariant;
    final product = widget.product;

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () async {
          // Mở màn hình chi tiết và cập nhật lại số giỏ hàng nếu có thay đổi khi quay về.
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(productId: product.id),
            ),
          );
          widget.onCartUpdated?.call();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Hiển thị ảnh sản phẩm hoặc biểu tượng thay thế nếu tải ảnh lỗi.
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(10),
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.image,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  // Hiển thị nhãn giảm giá ở góc trên bên trái ảnh.
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.discount,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  // Cho phép bật hoặc tắt trạng thái yêu thích.
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(4),
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color:
                              _isFavorite ? Colors.red : Colors.grey.shade700,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() => _isFavorite = !_isFavorite);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tên sản phẩm tối đa hai dòng để giữ bố cục thẻ gọn gàng.
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Hiển thị số sao, điểm đánh giá và số lượt nhận xét.
                  Row(
                    children: [
                      Row(
                        children: List.generate(
                          5,
                          (index) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${product.rating}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' (${product.reviewCount})',
                        style: TextStyle(fontSize: 10, color: subTextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // So sánh giá bán với giá gốc được gạch ngang.
                  Row(
                    children: [
                      Text(
                        product.price,
                        style: const TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          product.originalPrice,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: subTextColor,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Thêm sản phẩm vào giỏ hàng qua API và hiển thị nút Xem giỏ.
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(34),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _isAdding ? null : _handleAddToCart,
                      child: _isAdding
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Thêm vào giỏ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}