class CartItemModel {
  final String id;
  final String name;
  final int price; // Đơn giá VNĐ (VD: 5690000)
  final String imageUrl;
  int quantity;

  CartItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  // Parse từ JSON trả về của API DummyJSON (/carts)
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = (json['price'] as num?)?.toDouble() ?? 0;
    // Nếu API trả giá USD nhỏ (VD: 9.99) thì quy đổi sang VNĐ để khớp mốc freeship 500.000đ
    final vndPrice = rawPrice < 1000 ? (rawPrice * 25000).round() : rawPrice.round();

    return CartItemModel(
      id: json['id'].toString(),
      name: json['title'] ?? json['name'] ?? 'Sản phẩm',
      price: vndPrice,
      imageUrl: json['thumbnail'] ?? json['imageUrl'] ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toApiProduct() {
    return {
      'id': int.tryParse(id) ?? 1,
      'quantity': quantity,
    };
  }

  // Chuyển chuỗi giá "5.690.000 đ" thành số nguyên 5690000
  static int parsePriceString(String formattedPrice) {
    final digitsOnly = formattedPrice.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digitsOnly) ?? 0;
  }
}