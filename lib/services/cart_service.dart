import '../models/cart_item.dart';
import '../models/product.dart';
import 'api_service.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final List<CartItemModel> _items = [];
  final Map<String, int> _lastSyncedQuantities = {};

  List<CartItemModel> get items => _items;
  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Lưu trạng thái số lượng mới nhất từ server để đối chiếu khi gọi syncCartUpdate()
  void _updateSnapshot() {
    _lastSyncedQuantities
      ..clear()
      ..addEntries(_items.map((e) => MapEntry(e.id, e.quantity)));
  }

  /// GET /api/cart - Tải danh sách giỏ hàng thực tế từ server.dart
  Future<List<CartItemModel>> fetchCart({
    int userId = 1,
    bool forceRefresh = false,
  }) async {
    final remoteItems = await ApiService.getCart();
    _items
      ..clear()
      ..addAll(
        remoteItems.map((row) {
          final product = row['product'] as Product;
          final unitPrice = (row['unitPrice'] as int?) ?? 0;
          return CartItemModel(
            id: product.id,
            name: product.name,
            price: unitPrice > 0
                ? unitPrice
                : CartItemModel.parsePriceString(product.price),
            imageUrl: product.imageUrl,
            quantity: (row['quantity'] as int?) ?? 1,
          );
        }),
      );
    _updateSnapshot();
    return _items;
  }

  /// POST /api/cart/add - Thêm sản phẩm vào giỏ hàng trên server.dart
  Future<void> addToCart(
    Product product, {
    int quantity = 1,
    int userId = 1,
  }) async {
    await ApiService.addToCart(product.id, quantity: quantity);
    await fetchCart();
  }

  /// Cập nhật trực tiếp số lượng 1 sản phẩm (PUT /api/cart/update)
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }
    await ApiService.updateCartQuantity(productId, quantity);
    await fetchCart();
  }

  /// Xóa trực tiếp 1 sản phẩm khỏi giỏ (DELETE /api/cart/{productId})
  Future<void> removeItem(String productId) async {
    await ApiService.removeFromCart(productId);
    await fetchCart();
  }

  /// Đồng bộ cập nhật số lượng hoặc xóa món hàng khi màn hình chỉnh sửa trực tiếp list items
  Future<void> syncCartUpdate() async {
    final currentIds = _items.map((e) => e.id).toSet();

    // 1. Gọi DELETE cho các sản phẩm đã bị xóa khỏi _items
    for (final oldId in _lastSyncedQuantities.keys) {
      if (!currentIds.contains(oldId)) {
        await ApiService.removeFromCart(oldId);
      }
    }

    // 2. Gọi PUT hoặc DELETE cho các sản phẩm có thay đổi số lượng
    for (final item in List<CartItemModel>.from(_items)) {
      if (item.quantity <= 0) {
        await ApiService.removeFromCart(item.id);
      } else if (_lastSyncedQuantities[item.id] != item.quantity) {
        await ApiService.updateCartQuantity(item.id, item.quantity);
      }
    }

    await fetchCart();
  }

  /// POST /api/cart/checkout - Thanh toán và xóa sạch giỏ hàng trên server
  Future<void> checkoutAndClearCart() async {
    await ApiService.checkoutCart();
    _items.clear();
    _lastSyncedQuantities.clear();
  }
}