import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  /// IPv4 Wi-Fi của máy tính đang chạy server
  static const String serverIp = '10.14.135.225';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }
    return 'http://$serverIp:8080/api';
  }

  /// Tương thích với toàn bộ màn hình đang gọi ApiService.instance
  static final ApiServiceCompat instance = ApiServiceCompat._();

  static const Duration _timeout = Duration(seconds: 10);

  static String? _accessToken;
  static Map<String, dynamic>? _currentUser;
  static int _cachedCartCount = 2;

  static String? get accessToken => _accessToken;
  static Map<String, dynamic>? get currentUser => _currentUser;
  static int getCartBadgeCount() => _cachedCartCount;

  static void logout() {
    _accessToken = null;
    _currentUser = null;
  }

  static Map<String, dynamic> _decodeResponse(http.Response res) {
    final text = utf8.decode(res.bodyBytes);
    final data = text.isNotEmpty
        ? jsonDecode(text) as Map<String, dynamic>
        : <String, dynamic>{};

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['message'] ?? 'Lỗi kết nối API (${res.statusCode})');
    }
    return data;
  }

  static Product _mapToProduct(Map<String, dynamic> json) {
    final mainImg = json['imageUrl']?.toString() ?? '';
    final rawImages = json['images'] as List<dynamic>?;
    final imagesList = (rawImages != null && rawImages.isNotEmpty)
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[mainImg];

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameEn: json['nameEn']?.toString() ?? '',
      category: json['category']?.toString() ?? 'cat_all',
      price: json['price']?.toString() ?? '0 đ',
      originalPrice: json['originalPrice']?.toString() ?? '0 đ',
      discount: json['discount']?.toString() ?? '-0%',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      imageUrl: mainImg,
      images: imagesList,
      description: json['description']?.toString() ?? '',
      descriptionEn: json['descriptionEn']?.toString() ?? '',
    );
  }

  /// 1. POST /api/auth/login
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username.trim(),
            'password': password.trim(),
          }),
        )
        .timeout(_timeout);

    final data = _decodeResponse(res);
    final user = (data['user'] ?? data) as Map<String, dynamic>;
    _accessToken = data['accessToken']?.toString();
    _currentUser = user;
    return user;
  }

  /// 2. GET /api/auth/me
  static Future<Map<String, dynamic>> getProfile() async {
    final token = _accessToken ?? '';
    final res = await http
        .get(
          Uri.parse('$baseUrl/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(_timeout);

    final data = _decodeResponse(res);
    final user = (data['user'] ?? data) as Map<String, dynamic>;
    _currentUser = user;
    return user;
  }

  /// 3. GET /api/products
  static Future<List<Product>> getProducts({
    String category = 'cat_all',
    String query = '',
  }) async {
    final uri = Uri.parse('$baseUrl/products').replace(
      queryParameters: {'category': category, 'q': query},
    );
    final res = await http.get(uri).timeout(_timeout);
    final data = _decodeResponse(res);

    final list = data['products'] as List<dynamic>? ?? [];
    return list.map((e) => _mapToProduct(e as Map<String, dynamic>)).toList();
  }

  /// 4. GET /api/products/{id}
  static Future<Product> getProductDetail(dynamic productOrId) async {
    final id =
        productOrId is Product ? productOrId.id : productOrId.toString();
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/products/$id'))
          .timeout(_timeout);
      final data = _decodeResponse(res);
      final rawProduct = (data['product'] ?? data) as Map<String, dynamic>;
      return _mapToProduct(rawProduct);
    } catch (_) {
      if (productOrId is Product) return productOrId;
      rethrow;
    }
  }

  /// 5. GET /api/cart
  static Future<List<Map<String, dynamic>>> getCart() async {
    final res = await http.get(Uri.parse('$baseUrl/cart')).timeout(_timeout);
    final data = _decodeResponse(res);
    _cachedCartCount = (data['totalItems'] as num?)?.toInt() ?? 0;

    final rawItems = data['items'] as List<dynamic>? ?? [];
    return rawItems.map((row) {
      final map = row as Map<String, dynamic>;
      return {
        'product': _mapToProduct(map['product'] as Map<String, dynamic>),
        'quantity': (map['quantity'] as num?)?.toInt() ?? 1,
        'unitPrice': (map['unitPrice'] as num?)?.toInt() ?? 0,
        'subtotal': (map['subtotal'] as num?)?.toInt() ?? 0,
      };
    }).toList();
  }

  /// 6. POST /api/cart/add
  static Future<int> addToCart(String productId, {int quantity = 1}) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/cart/add'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'productId': productId, 'quantity': quantity}),
        )
        .timeout(_timeout);

    final data = _decodeResponse(res);
    _cachedCartCount = (data['totalItems'] as num?)?.toInt() ?? _cachedCartCount;
    return _cachedCartCount;
  }

  /// 7. PUT /api/cart/update
  static Future<void> updateCartQuantity(String productId, int quantity) async {
    final res = await http
        .put(
          Uri.parse('$baseUrl/cart/update'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'productId': productId, 'quantity': quantity}),
        )
        .timeout(_timeout);

    final data = _decodeResponse(res);
    _cachedCartCount = (data['totalItems'] as num?)?.toInt() ?? _cachedCartCount;
  }

  /// 8. DELETE /api/cart/{productId}
  static Future<void> removeFromCart(String productId) async {
    final res = await http
        .delete(Uri.parse('$baseUrl/cart/$productId'))
        .timeout(_timeout);

    final data = _decodeResponse(res);
    _cachedCartCount = (data['totalItems'] as num?)?.toInt() ?? _cachedCartCount;
  }

  /// 9. POST /api/cart/checkout
  static Future<void> checkoutCart() async {
    final res = await http
        .post(Uri.parse('$baseUrl/cart/checkout'))
        .timeout(_timeout);

    _decodeResponse(res);
    _cachedCartCount = 0;
  }

  static String formatVnd(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      if (i > 0 && posFromEnd % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '$buffer đ';
  }
}

/// Lớp chuyển tiếp gọi thẳng vào các hàm static của ApiService
class ApiServiceCompat {
  ApiServiceCompat._();

  String? get accessToken => ApiService.accessToken;
  Map<String, dynamic>? get currentUser => ApiService.currentUser;
  int getCartBadgeCount() => ApiService.getCartBadgeCount();

  Future<bool> login(String username, String password) async {
    try {
      await ApiService.login(username: username, password: password);
      return true;
    } catch (e) {
      if (e.toString().contains('không chính xác')) {
        return false;
      }
      throw Exception('Không kết nối được tới ${ApiService.baseUrl} ($e)');
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String fullName,
    required String email,
    String phone = '',
  }) async {
    return username.trim().isNotEmpty && password.trim().isNotEmpty;
  }

  Future<Map<String, dynamic>> getProfile() => ApiService.getProfile();

  Future<List<Product>> getProducts({
    String category = 'cat_all',
    String query = '',
  }) =>
      ApiService.getProducts(category: category, query: query);

  Future<Product> getProductDetail(dynamic productOrId) =>
      ApiService.getProductDetail(productOrId);

  Future<List<Map<String, dynamic>>> getCart() => ApiService.getCart();

  Future<int> addToCart(String productId, {int quantity = 1}) =>
      ApiService.addToCart(productId, quantity: quantity);

  Future<void> updateCartQuantity(String productId, int quantity) =>
      ApiService.updateCartQuantity(productId, quantity);

  Future<void> removeFromCart(String productId) =>
      ApiService.removeFromCart(productId);

  Future<void> checkoutCart() => ApiService.checkoutCart();

  String formatVnd(int amount) => ApiService.formatVnd(amount);

  void logout() => ApiService.logout();
}