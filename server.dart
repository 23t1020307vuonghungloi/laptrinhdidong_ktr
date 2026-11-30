import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

// 1. DATABASE TÀI KHOẢN
final usersDb = <Map<String, dynamic>>[
  {
    'id': 1,
    'username': 'vuonghungloi',
    'password': '123',
    'firstName': 'Vương Hưng',
    'lastName': 'Lợi',
    'email': 'vuonghungloi@gmail.com',
    'role': 'Sinh viên',
    'image': 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png',
  },
  {
    'id': 2,
    'username': 'admin',
    'password': '123',
    'firstName': 'Quản Trị',
    'lastName': 'Viên',
    'email': 'admin@shopeasy.vn',
    'role': 'Admin',
    'image': 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png',
  },
];

// 2. DATABASE 12 SẢN PHẨM (Mỗi sản phẩm có 3 ảnh để chọn trong chi tiết)
final productsDb = <Map<String, dynamic>>[
  {
    'id': '1',
    'name': 'Điện thoại iPhone 15 Pro Max 256GB',
    'nameEn': 'iPhone 15 Pro Max 256GB Smartphone',
    'category': 'cat_phone',
    'price': '29.990.000 đ',
    'originalPrice': '34.990.000 đ',
    'discount': '-14%',
    'rating': 4.9,
    'reviewCount': 210,
    'imageUrl':
        'https://bizweb.dktcdn.net/thumb/1024x1024/100/459/953/products/iphone-15-pro-max-natural.jpg',
    'images': [
      'https://bizweb.dktcdn.net/thumb/1024x1024/100/459/953/products/iphone-15-pro-max-natural.jpg',
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/i/p/iphone15-pro-max-titan-den.jpg',
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/i/p/iphone-15-plus_1__1.png',
    ],
    'description':
        '''iPhone 15 Pro Max sở hữu khung viền Titan chuẩn hàng không vũ trụ siêu bền nhẹ, nút Tác Vụ (Action Button) tùy chỉnh nhanh cùng chip A17 Pro 3nm đầu tiên trên thế giới.

Thông số kỹ thuật nổi bật:
- Màn hình: 6.7 inch Super Retina XDR OLED, ProMotion 120Hz, Dynamic Island
- Vi xử lý & Bộ nhớ: Chip Apple A17 Pro (6 nhân GPU), bộ nhớ trong 256GB
- Hệ thống Camera: Chính 48MP + Siêu rộng 12MP + Telephoto 5x 12MP, quay video ProRes 4K
- Kết nối & Kháng nước: Cổng USB-C chuẩn USB 3 (10Gbps), kháng nước bụi IP68
- Thời lượng pin: Xem video liên tục lên đến 29 giờ, hỗ trợ sạc nhanh và sạc MagSafe

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Điện thoại iPhone 15 Pro Max, cáp sạc USB-C bọc dù, que lấy SIM, sách hướng dẫn
- Bảo hành chính hãng Apple Việt Nam 12 tháng, lỗi 1 đổi 1 trong 30 ngày đầu''',
    'descriptionEn':
        'iPhone 15 Pro Max features an aerospace-grade titanium design, Action Button, 6.7-inch ProMotion display, and A17 Pro chip.',
  },
  {
    'id': '2',
    'name': 'Laptop MacBook Air M2 13.6 inch',
    'nameEn': 'MacBook Air M2 13.6-inch Laptop',
    'category': 'cat_laptop',
    'price': '24.500.000 đ',
    'originalPrice': '27.990.000 đ',
    'discount': '-12%',
    'rating': 4.8,
    'reviewCount': 85,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook_air_m2_1_2.jpg',
    'images': [
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook_air_m2_1_2.jpg',
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook-pro-14-inch-m3-2023_1_.png',
      'https://cellphones.com.vn/media/catalog/product/m/a/macbook_air_m2_3_2.jpg',
    ],
    'description':
        '''MacBook Air M2 gây ấn tượng với thiết kế vỏ nhôm nguyên khối siêu mỏng chỉ 11.3 mm, trọng lượng nhẹ 1.24 kg và thiết kế không quạt tản nhiệt vận hành hoàn toàn yên tĩnh.

Thông số kỹ thuật nổi bật:
- Màn hình: 13.6 inch Liquid Retina (2560 x 1664), độ sáng 500 nits, hỗ trợ 1 tỷ màu
- Hiệu năng: Chip Apple M2 (8 nhân CPU, 8 nhân GPU), xử lý mượt mà đồ họa 2D và dựng phim
- Âm thanh & Camera: Webcam FaceTime HD 1080p, hệ thống 4 loa hỗ trợ Spatial Audio
- Cổng kết nối: Cổng sạc nam châm MagSafe 3, 2 cổng Thunderbolt / USB 4, jack tai nghe 3.5mm
- Thời lượng pin: Hoạt động bền bỉ lên đến 18 giờ cho một lần sạc đầy

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: MacBook Air M2, củ sạc USB-C 30W, cáp sạc USB-C sang MagSafe 3
- Bảo hành chính hãng Apple 12 tháng toàn quốc''',
    'descriptionEn':
        'MacBook Air M2 features an ultra-thin 1.24 kg fanless design, 13.6-inch Liquid Retina display, and up to 18 hours of battery life.',
  },
  {
    'id': '3',
    'name': 'Đồng hồ Apple Watch Series 9 GPS',
    'nameEn': 'Apple Watch Series 9 GPS Smartwatch',
    'category': 'cat_watch',
    'price': '9.890.000 đ',
    'originalPrice': '11.490.000 đ',
    'discount': '-13%',
    'rating': 4.7,
    'reviewCount': 45,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/358x/media/catalog/product/v/n/vn_apple_watch_series_9_gps_41mm_productred_aluminum_productred_sport_band_pdp_image_position-1_1.jpg',
    'images': [
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/v/n/vn_apple_watch_series_9_gps_41mm_productred_aluminum_productred_sport_band_pdp_image_position-1_1.jpg',
      'https://cellphones.com.vn/media/catalog/product/v/n/vn_apple_watch_series_9_gps_41mm_silver_aluminum_storm_blue_sport_band_pdp_image_position-1_1_1.jpg',
      'https://cellphones.com.vn/media/catalog/product/v/n/vn_apple_watch_series_9_gps_41mm_pink_aluminum_light_pink_sport_band_pdp_image_position-1_1_1.jpg',
    ],
    'description':
        '''Apple Watch Series 9 GPS trang bị chip S9 SiP mạnh mẽ cho phép điều khiển đồng hồ bằng thao tác chạm hai lần (Double Tap) mà không cần chạm vào màn hình.

Thông số kỹ thuật nổi bật:
- Màn hình: Retina LTPO OLED Always-On sáng tối đa 2000 nits, hiển thị rõ ngoài trời nắng gắt
- Vi xử lý: Chip S9 SiP lõi kép kết hợp chip Ultra Wideband thế hệ thứ 2 tìm iPhone chính xác
- Theo dõi sức khỏe: Đo nhịp tim, nồng độ oxy trong máu (SpO2), điện tâm đồ (ECG), theo dõi giấc ngủ
- Luyện tập & Kháng nước: Hỗ trợ đa dạng chế độ thể thao, chuẩn chống nước bơi lội 50m (WR50)
- Thời lượng pin: Lên đến 18 giờ sử dụng tiêu chuẩn và 36 giờ ở chế độ Nguồn điện thấp

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Mặt đồng hồ nhôm, dây đeo thể thao Sport Band, cáp sạc nhanh từ tính USB-C
- Bảo hành chính hãng Apple 12 tháng''',
    'descriptionEn':
        'Apple Watch Series 9 is powered by the S9 SiP with Double Tap gesture support, 2000-nit Always-On Retina display, and advanced health sensors.',
  },
  {
    'id': '4',
    'name': 'Tai nghe Bluetooth AirPods Pro Gen 2',
    'nameEn': 'AirPods Pro Gen 2 Bluetooth Earbuds',
    'category': 'cat_accessory',
    'price': '5.690.000 đ',
    'originalPrice': '6.790.000 đ',
    'discount': '-16%',
    'rating': 4.9,
    'reviewCount': 310,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/x/media/catalog/product/a/i/airpods_pro_2_sep24_pdp_image_position_2__vn-vi.jpg',
    'images': [
      'https://cdn2.cellphones.com.vn/x/media/catalog/product/a/i/airpods_pro_2_sep24_pdp_image_position_2__vn-vi.jpg',
      'https://cellphones.com.vn/media/catalog/product/a/i/airpods_pro_2_sep24_pdp_image_position_1__vn-vi.jpg',
     
    ],
    'description':
        '''AirPods Pro Gen 2 (bản cổng sạc USB-C) tích hợp chip H2 mang lại khả năng chống ồn chủ động (ANC) gấp đôi thế hệ trước cùng chất âm sống động chi tiết.

Thông số kỹ thuật nổi bật:
- Công nghệ âm thanh: Chip Apple H2, Âm thanh thích ứng (Adaptive Audio), Xuyên âm và Âm thanh không gian cá nhân hóa
- Điều khiển cảm ứng: Vuốt trực tiếp trên thân tai nghe để tăng giảm âm lượng hoặc chuyển chế độ
- Hộp sạc MagSafe USB-C: Tích hợp loa báo âm thanh tìm kiếm, chip U1 tìm chính xác và lỗ gắn dây đeo
- Kháng bụi & nước: Đạt chuẩn IP54 cho cả tai nghe lẫn hộp sạc, yên tâm khi tập luyện thể thao
- Thời lượng pin: Nghe liên tục 6 giờ (bật ANC) và lên đến 30 giờ khi kết hợp cùng hộp sạc

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Tai nghe AirPods Pro 2, hộp sạc MagSafe USB-C, 4 cặp đệm tai silicon (XS, S, M, L), cáp USB-C
- Bảo hành chính hãng Apple Việt Nam 12 tháng''',
    'descriptionEn':
        'AirPods Pro Gen 2 with the H2 chip delivers up to 2x more Active Noise Cancellation, Adaptive Audio, and a USB-C MagSafe Charging Case.',
  },
  {
    'id': '5',
    'name': 'Điện thoại Samsung Galaxy S24 Ultra 256GB',
    'nameEn': 'Samsung Galaxy S24 Ultra 256GB Smartphone',
    'category': 'cat_phone',
    'price': '27.490.000 đ',
    'originalPrice': '33.990.000 đ',
    'discount': '-19%',
    'rating': 4.9,
    'reviewCount': 178,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/358x/media/catalog/product/s/s/ss-s24-ultra-xam-222.png',
    'images': [
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/s/s/ss-s24-ultra-xam-222.png',
      'https://cellphones.com.vn/media/catalog/product/g/a/galaxy-s24-ultra-tim_1_3.png',
      'https://cellphones.com.vn/media/catalog/product/g/a/galaxy-s24-ultra-vang_1_3.png',
    ],
    'description':
        '''Samsung Galaxy S24 Ultra là flagship Android toàn diện với khung viền Titan cứng cáp, bút S-Pen tích hợp sẵn trong thân máy và bộ tính năng trí tuệ nhân tạo Galaxy AI thông minh.

Thông số kỹ thuật nổi bật:
- Màn hình: 6.8 inch Dynamic AMOLED 2X phẳng, độ phân giải QHD+, tần số quét 120Hz, kính Gorilla Armor chống chói
- Hiệu năng: Chip Snapdragon 8 Gen 3 for Galaxy tối ưu chơi game nặng và xử lý tác vụ AI
- Camera chuyên nghiệp: Camera chính 200MP + Tele tiềm vọng 50MP zoom quang 5x + Siêu rộng 12MP
- Tính năng Galaxy AI: Khoanh tròn để tìm kiếm, phiên dịch cuộc gọi trực tiếp, trợ lý chỉnh sửa ảnh thông minh
- Pin & Sạc: Dung lượng 5.000mAh, hỗ trợ sạc nhanh siêu tốc 45W và sạc không dây

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Điện thoại Galaxy S24 Ultra, bút S-Pen, cáp sạc USB-C, que lấy SIM, sách hướng dẫn
- Bảo hành chính hãng Samsung Việt Nam 12 tháng''',
    'descriptionEn':
        'Samsung Galaxy S24 Ultra features a titanium frame, built-in S-Pen, 200MP quad camera, Snapdragon 8 Gen 3, and Galaxy AI.',
  },
  {
    'id': '6',
    'name': 'Điện thoại iPhone 15 128GB Chính hãng',
    'nameEn': 'iPhone 15 128GB Smartphone',
    'category': 'cat_phone',
    'price': '19.490.000 đ',
    'originalPrice': '22.990.000 đ',
    'discount': '-15%',
    'rating': 4.8,
    'reviewCount': 154,
    'imageUrl':
        'https://cellphones.com.vn/media/catalog/product/i/p/iphone-15-hong.png',
    'images': [
      'https://cellphones.com.vn/media/catalog/product/i/p/iphone-15-hong.png',
      'https://cellphones.com.vn/media/catalog/product/i/p/iphone-15-128gb-xanh-la.png',
      'https://cellphones.com.vn/media/catalog/product/i/p/iphone-15-128gb-xanh-duong.png',
    ],
    'description':
        '''iPhone 15 128GB mang thiết kế mặt lưng kính pha màu nhám mịn sang trọng, khung nhôm bo cong nhẹ cầm nắm thoải mái cùng màn hình Dynamic Island trực quan.

Thông số kỹ thuật nổi bật:
- Màn hình: 6.1 inch Super Retina XDR OLED, độ sáng tối đa ngoài trời lên tới 2000 nits
- Vi xử lý: Chip Apple A16 Bionic 5 nhân GPU mạnh mẽ, tiết kiệm năng lượng
- Camera nâng cấp: Cảm biến chính 48MP hỗ trợ chụp Telephoto 2x sắc nét và chân dung thế hệ mới
- Cổng kết nối: Chuyển sang cổng USB-C tiện lợi dùng chung cáp sạc với iPad và MacBook
- Độ bền & Pin: Mặt kính Ceramic Shield siêu cứng, kháng nước bụi IP68, xem video đến 20 giờ

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Điện thoại iPhone 15, cáp sạc USB-C bọc dù, que lấy SIM, sách hướng dẫn
- Bảo hành chính hãng Apple Việt Nam 12 tháng''',
    'descriptionEn':
        'iPhone 15 brings Dynamic Island, a 48MP Main camera with 2x Telephoto, A16 Bionic chip, and USB-C connectivity.',
  },
  {
    'id': '7',
    'name': 'Điện thoại Samsung Galaxy Z Flip5 256GB',
    'nameEn': 'Samsung Galaxy Z Flip5 256GB Foldable Phone',
    'category': 'cat_phone',
    'price': '16.990.000 đ',
    'originalPrice': '25.990.000 đ',
    'discount': '-35%',
    'rating': 4.7,
    'reviewCount': 92,
    'imageUrl':
        'https://cellphones.com.vn/media/catalog/product/s/a/samsung-z-lip5_3__2.png',
    'images': [
      'https://cellphones.com.vn/media/catalog/product/s/a/samsung-z-lip5_3__2.png',
      'https://cellphones.com.vn/media/catalog/product/s/a/samsung-z-lip5_2__2.png',
      
    ],
    'description':
        '''Samsung Galaxy Z Flip5 sở hữu bản lề Flex gập khít không kẽ hở thời trang, dễ dàng bỏ gọn vào túi áo hoặc túi xách nhỏ với màn hình phụ đa năng cỡ lớn.

Thông số kỹ thuật nổi bật:
- Màn hình phụ Flex Window: 3.4 inch Super AMOLED trả lời tin nhắn, xem bản đồ và chụp selfie nhanh không cần mở máy
- Màn hình chính: 6.7 inch Dynamic AMOLED 2X FHD+, tần số quét thích ứng 1 - 120Hz
- Hiệu năng: Chip Snapdragon 8 Gen 2 for Galaxy, RAM 8GB, bộ nhớ trong 256GB thoải mái lưu trữ
- Camera FlexCam: Bộ đôi camera sau 12MP hỗ trợ gập góc linh hoạt chụp ảnh rảnh tay không cần tripod
- Độ bền & Pin: Khung viền Armor Aluminum, kháng nước IPX8, pin kép 3.700mAh sạc nhanh 25W

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Điện thoại Galaxy Z Flip5, cáp sạc USB-C, que lấy SIM, sách hướng dẫn
- Bảo hành chính hãng Samsung Việt Nam 12 tháng''',
    'descriptionEn':
        'Samsung Galaxy Z Flip5 features a gapless Flex Hinge design, 3.4-inch Flex Window cover screen, and Snapdragon 8 Gen 2.',
  },
  {
    'id': '8',
    'name': 'Điện thoại iPhone 14 Pro Max 128GB',
    'nameEn': 'iPhone 14 Pro Max 128GB Smartphone',
    'category': 'cat_phone',
    'price': '24.990.000 đ',
    'originalPrice': '29.990.000 đ',
    'discount': '-17%',
    'rating': 4.8,
    'reviewCount': 265,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/358x/media/catalog/product/t/_/t_m_18.png',
    'images': [
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/t/_/t_m_18.png',
      'https://cellphones.com.vn/media/catalog/product/x/_/x_m_24_1.png',
      'https://cellphones.com.vn/media/catalog/product/v/_/v_ng_18_2.png',
    ],
    'description':
        '''iPhone 14 Pro Max nổi bật với khung viền thép không gỉ bóng bẩy, màn hình luôn bật (Always-On Display) và cụm Dynamic Island hiển thị thông báo trực quan.

Thông số kỹ thuật nổi bật:
- Màn hình: 6.7 inch Super Retina XDR OLED, ProMotion 120Hz mượt mà, độ sáng tối đa 2000 nits
- Vi xử lý: Chip Apple A16 Bionic tiến trình 4nm xử lý tác vụ nặng và đồ họa ổn định lâu dài
- Hệ thống Camera Pro: Camera chính 48MP hỗ trợ chụp ảnh ProRAW, quay phim điện ảnh Cinematic 4K
- An toàn & Kháng nước: Tính năng Phát hiện va chạm (Crash Detection), chuẩn chống nước bụi IP68
- Thời lượng pin: Xem video liên tục đến 29 giờ, hỗ trợ sạc nhanh và sạc không dây MagSafe

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Điện thoại iPhone 14 Pro Max, cáp USB-C sang Lightning, que lấy SIM, sách hướng dẫn
- Bảo hành chính hãng Apple Việt Nam 12 tháng''',
    'descriptionEn':
        'iPhone 14 Pro Max comes with a 6.7-inch Super Retina XDR ProMotion display, Dynamic Island, 48MP Pro camera, and A16 Bionic chip.',
  },
  {
    'id': '9',
    'name': 'Laptop MacBook Pro 14 inch M3 512GB',
    'nameEn': 'MacBook Pro 14-inch M3 512GB Laptop',
    'category': 'cat_laptop',
    'price': '37.990.000 đ',
    'originalPrice': '41.990.000 đ',
    'discount': '-10%',
    'rating': 4.9,
    'reviewCount': 64,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook-pro-14-inch-m3-2023_1_.png',
    'images': [
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook-pro-14-inch-m3-2023_1_.png',
      'https://cdn2.cellphones.com.vn/358x/media/catalog/product/m/a/macbook_air_m2_1_2.jpg',
      
    ],
    'description':
        '''MacBook Pro 14 inch M3 là cỗ máy làm việc chuyên nghiệp dành cho lập trình viên, designer và nhà sáng tạo nội dung với hiệu năng đồ họa thế hệ mới và màn hình XDR xuất sắc.

Thông số kỹ thuật nổi bật:
- Màn hình: 14.2 inch Liquid Retina XDR mini-LED, ProMotion 120Hz, độ sáng HDR đỉnh 1600 nits
- Vi xử lý & Lưu trữ: Chip Apple M3 (8 nhân CPU, 10 nhân GPU hỗ trợ Ray Tracing), ổ cứng SSD 512GB tốc độ cao
- Cổng kết nối đầy đủ: MagSafe 3, 2 cổng Thunderbolt / USB 4, cổng HDMI xuất màn hình ngoài, khe thẻ nhớ SDXC
- Âm thanh & Bàn phím: Hệ thống 6 loa trầm khử rung, bàn phím Magic Keyboard có đèn nền và Touch ID
- Thời lượng pin: Lâu nhất trên dòng Mac với thời gian sử dụng lên đến 22 giờ liên tục

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: MacBook Pro 14 inch M3, củ sạc nhanh USB-C 70W, cáp USB-C sang MagSafe 3
- Bảo hành chính hãng Apple 12 tháng toàn quốc''',
    'descriptionEn':
        'MacBook Pro 14-inch with M3 chip delivers hardware-accelerated ray tracing, Liquid Retina XDR 120Hz display, and 22-hour battery life.',
  },
  {
    'id': '10',
    'name': 'Laptop ASUS Vivobook 15 OLED i5-13500H',
    'nameEn': 'ASUS Vivobook 15 OLED Core i5 Laptop',
    'category': 'cat_laptop',
    'price': '16.490.000 đ',
    'originalPrice': '19.490.000 đ',
    'discount': '-15%',
    'rating': 4.6,
    'reviewCount': 73,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/t/e/text_ng_n_2__2_57.png',
    'images': [
      'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/t/e/text_ng_n_2__2_57.png',
      'https://cellphones.com.vn/media/catalog/product/l/a/laptop-asus-vivobook-15-oled-a1505va-ma468w_1_.png',
      
    ],
    'description':
        '''ASUS Vivobook 15 OLED trang bị chip hiệu năng cao dòng H cùng màn hình OLED chuẩn màu điện ảnh, đáp ứng xuất sắc nhu cầu học tập, văn phòng đa nhiệm và thiết kế đồ họa.

Thông số kỹ thuật nổi bật:
- Màn hình: 15.6 inch Full HD OLED, dải màu 100% DCI-P3, tốc độ phản hồi 0.2ms, đạt chuẩn bảo vệ mắt TÜV Rheinland
- Vi xử lý: Intel Core i5-13500H thế hệ 13 (12 nhân, 16 luồng, xung nhịp tối đa 4.7GHz)
- Thiết kế tiện dụng: Bản lề mở phẳng 180 độ dễ dàng chia sẻ nội dung, phủ lớp kháng khuẩn ASUS Antimicrobial Guard Plus
- Kết nối & Bảo mật: Wi-Fi 6E tốc độ cao, đa dạng cổng USB-C, USB-A, HDMI và nắp che webcam vật lý riêng tư
- Trọng lượng: Mỏng 17.9 mm, nặng 1.7 kg dễ dàng mang theo đi học và đi làm hằng ngày

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Laptop ASUS Vivobook 15 OLED, bộ sạc nguồn 90W, sách hướng dẫn sử dụng
- Bảo hành chính hãng ASUS Việt Nam 24 tháng''',
    'descriptionEn':
        'ASUS Vivobook 15 OLED features a 15.6-inch 100% DCI-P3 OLED display, Intel Core i5-13500H processor, and 180-degree lay-flat hinge.',
  },
  {
    'id': '11',
    'name': 'Đồng hồ Samsung Galaxy Watch6 Classic 43mm',
    'nameEn': 'Samsung Galaxy Watch6 Classic 43mm Smartwatch',
    'category': 'cat_watch',
    'price': '6.490.000 đ',
    'originalPrice': '8.990.000 đ',
    'discount': '-28%',
    'rating': 4.8,
    'reviewCount': 58,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/s/m/sm-r960_001_front_silver_1_1.png',
    'images': [
      'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/s/m/sm-r960_001_front_silver_1_1.png',
      'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/s/m/sm-r950_001_front_black_1_1.png',
      
    ],
    'description':
        '''Samsung Galaxy Watch6 Classic 43mm mang vẻ đẹp đồng hồ cơ truyền thống với khung thép không gỉ và vòng bezel xoay vật lý đặc trưng giúp thao tác cuộn menu cực kỳ mượt mà.

Thông số kỹ thuật nổi bật:
- Thiết kế & Màn hình: Mặt kính Sapphire Crystal chống trầy xước, màn hình 1.3 inch Super AMOLED Always-On sắc nét
- Vi xử lý & Hệ điều hành: Chip Exynos W930 lõi kép, chạy Wear OS hỗ trợ cài đặt Google Maps, Spotify, thanh toán không chạm
- Chăm sóc sức khỏe toàn diện: Cảm biến BIA phân tích thành phần cơ thể (tỷ lệ mỡ, cơ xương), đo điện tâm đồ ECG và huấn luyện giấc ngủ
- Độ bền chuẩn quân đội: Kháng nước bụi IP68, chịu áp lực nước 5ATM và đạt tiêu chuẩn độ bền MIL-STD-810H
- Pin & Sạc: Dung lượng pin 300mAh sử dụng lên đến 40 giờ, hỗ trợ sạc nhanh không dây từ tính

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Đồng hồ Galaxy Watch6 Classic 43mm, dây đeo Hybrid Eco-Leather, đế sạc nhanh không dây USB-C
- Bảo hành chính hãng Samsung Việt Nam 12 tháng''',
    'descriptionEn':
        'Samsung Galaxy Watch6 Classic 43mm features a stainless steel case, physical rotating bezel, sapphire crystal glass, and BIA body analysis.',
  },
  {
    'id': '12',
    'name': 'Pin sạc dự phòng Anker PowerCore 10.000mAh',
    'nameEn': 'Anker PowerCore 10,000mAh Power Bank',
    'category': 'cat_accessory',
    'price': '650.000 đ',
    'originalPrice': '890.000 đ',
    'discount': '-27%',
    'rating': 4.9,
    'reviewCount': 412,
    'imageUrl':
        'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/a/n/anker_a1247_1.png',
    'images': [
      'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/a/n/anker_a1247_1.png',
      'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:358/q:100/plain/https://cellphones.com.vn/media/catalog/product/a/n/anker_a1247_3.png',
      
    ],
    'description':
        '''Pin sạc dự phòng Anker PowerCore 10.000mAh nằm trong top phụ kiện nhỏ gọn nhất phân khúc với kích thước chỉ tương đương một chiếc thẻ ngân hàng, dễ dàng mang theo mọi lúc mọi nơi.

Thông số kỹ thuật nổi bật:
- Dung lượng thực tế: 10.000mAh cung cấp khoảng 2 lần sạc đầy cho iPhone hoặc 1.8 lần cho smartphone Android
- Công nghệ sạc thông minh: Tích hợp độc quyền PowerIQ và VoltageBoost tự động nhận diện thiết bị để tối ưu tốc độ sạc
- Chế độ sạc nhỏ giọt (Trickle-Charging): Cung cấp dòng điện an toàn cho thiết bị công suất thấp như tai nghe Bluetooth, đồng hồ thông minh
- An toàn tuyệt đối: Hệ thống bảo vệ MultiProtect 11 lớp chống quá nhiệt, quá dòng và đoản mạch
- Thiết kế bền bỉ: Trọng lượng siêu nhẹ chỉ ~180g, bề mặt vân nhám chống bám vân tay và chống trầy xước

Bộ sản phẩm & Bảo hành:
- Trong hộp gồm: Pin sạc dự phòng Anker PowerCore 10.000mAh, cáp sạc đi kèm, túi lưới chống sốc du lịch
- Bảo hành chính hãng Anker 18 tháng 1 đổi 1''',
    'descriptionEn':
        'Anker PowerCore 10,000mAh offers an ultra-compact pocket-sized design, PowerIQ fast charging, and MultiProtect safety system.',
  },
];

// 3. DATABASE GIỎ HÀNG & TOKEN ĐANG HOẠT ĐỘNG
final List<Map<String, dynamic>> cartDb = [
  {'productId': '1', 'quantity': 1},
  {'productId': '4', 'quantity': 1},
];
final Map<String, Map<String, dynamic>> activeTokens = {};

int _parsePrice(String priceText) {
  final digits = priceText.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digits) ?? 0;
}

Map<String, dynamic> _buildCartPayload({String? message}) {
  int totalAmount = 0;
  int totalItems = 0;
  final List<Map<String, dynamic>> items = [];

  for (final row in cartDb) {
    final idx = productsDb.indexWhere((p) => p['id'] == row['productId']);
    if (idx == -1) continue;

    final prod = productsDb[idx];
    final qty = (row['quantity'] as num).toInt();
    final unitPrice = _parsePrice(prod['price'].toString());
    final subtotal = unitPrice * qty;

    totalAmount += subtotal;
    totalItems += qty;

    items.add({
      'product': prod,
      'quantity': qty,
      'unitPrice': unitPrice,
      'subtotal': subtotal,
    });
  }

  return {
    'success': true,
    if (message != null) 'message': message,
    'totalItems': totalItems,
    'totalAmount': totalAmount,
    'items': items,
  };
}

Response _jsonResponse(int statusCode, Object body) {
  return Response(
    statusCode,
    body: jsonEncode(body),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
    },
  );
}

Future<Map<String, dynamic>> _readJsonBody(Request request) async {
  final raw = await request.readAsString();
  if (raw.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(raw);
  if (decoded is Map<String, dynamic>) return decoded;
  throw const FormatException('JSON body phải là một Object');
}

void main() async {
  final router = Router();

  // ---------------- 1. API ĐĂNG NHẬP ----------------
  router.post('/api/auth/login', (Request request) async {
    final payload = await _readJsonBody(request);
    final username = (payload['username'] ?? '').toString().trim().toLowerCase();
    final password = (payload['password'] ?? '').toString().trim();

    if (username.isEmpty || password.isEmpty) {
      return _jsonResponse(400, {
        'success': false,
        'message': 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu!',
      });
    }

    final idx = usersDb.indexWhere(
      (u) =>
          (u['username'].toString().toLowerCase() == username ||
              u['email'].toString().toLowerCase() == username) &&
          u['password'].toString() == password,
    );

    if (idx == -1) {
      return _jsonResponse(401, {
        'success': false,
        'message': 'Tên đăng nhập hoặc mật khẩu không chính xác!',
      });
    }

    final user = Map<String, dynamic>.from(usersDb[idx])..remove('password');
    final token = base64Encode(
      utf8.encode(
        'shopeasy_${user['id']}_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
    activeTokens[token] = user;

    return _jsonResponse(200, {
      'success': true,
      'message': 'Đăng nhập thành công',
      'accessToken': token,
      'user': user,
    });
  });

  // ---------------- 2. API LẤY PROFILE ----------------
  router.get('/api/auth/me', (Request request) {
    final authHeader = request.headers['authorization'] ?? '';
    final token = authHeader.replaceFirst('Bearer ', '').trim();
    final user = activeTokens[token];

    if (token.isEmpty || user == null) {
      return _jsonResponse(401, {
        'success': false,
        'message': 'Token không hợp lệ hoặc chưa đăng nhập!',
      });
    }

    return _jsonResponse(200, {'success': true, 'user': user});
  });

  // ---------------- 3. API DANH SÁCH SẢN PHẨM ----------------
  router.get('/api/products', (Request request) {
    final category = request.url.queryParameters['category'] ?? 'cat_all';
    final query = (request.url.queryParameters['q'] ?? '').trim().toLowerCase();

    final filtered = productsDb.where((p) {
      final matchCat = category == 'cat_all' || p['category'] == category;
      final matchQuery = query.isEmpty ||
          p['name'].toString().toLowerCase().contains(query) ||
          p['nameEn'].toString().toLowerCase().contains(query);
      return matchCat && matchQuery;
    }).toList();

    return _jsonResponse(200, {
      'success': true,
      'total': filtered.length,
      'products': filtered,
    });
  });

  // ---------------- 4. API CHI TIẾT SẢN PHẨM ----------------
  router.get('/api/products/<id>', (Request request, String id) {
    final idx = productsDb.indexWhere((p) => p['id'] == id);
    if (idx == -1) {
      return _jsonResponse(404, {
        'success': false,
        'message': 'Không tìm thấy sản phẩm có ID = $id',
      });
    }
    return _jsonResponse(200, {'success': true, 'product': productsDb[idx]});
  });

  // ---------------- 5. API XEM GIỎ HÀNG ----------------
  router.get('/api/cart', (Request request) {
    return _jsonResponse(200, _buildCartPayload());
  });

  // ---------------- 6. API THÊM VÀO GIỎ HÀNG ----------------
  router.post('/api/cart/add', (Request request) async {
    final payload = await _readJsonBody(request);
    final productId = (payload['productId'] ?? '').toString().trim();
    final quantity = (payload['quantity'] as num?)?.toInt() ?? 1;

    if (productId.isEmpty || quantity <= 0) {
      return _jsonResponse(400, {
        'success': false,
        'message': 'productId không được trống và quantity phải lớn hơn 0!',
      });
    }

    final prodExists = productsDb.any((p) => p['id'] == productId);
    if (!prodExists) {
      return _jsonResponse(404, {
        'success': false,
        'message': 'Sản phẩm ID $productId không tồn tại',
      });
    }

    final idx = cartDb.indexWhere((e) => e['productId'] == productId);
    if (idx != -1) {
      cartDb[idx]['quantity'] = (cartDb[idx]['quantity'] as int) + quantity;
    } else {
      cartDb.add({'productId': productId, 'quantity': quantity});
    }

    return _jsonResponse(
      200,
      _buildCartPayload(message: 'Đã thêm sản phẩm vào giỏ hàng'),
    );
  });

  // ---------------- 7. API CẬP NHẬT SỐ LƯỢNG GIỎ HÀNG ----------------
  router.put('/api/cart/update', (Request request) async {
    final payload = await _readJsonBody(request);
    final productId = (payload['productId'] ?? '').toString().trim();
    final quantity = (payload['quantity'] as num?)?.toInt();

    if (productId.isEmpty || quantity == null) {
      return _jsonResponse(400, {
        'success': false,
        'message': 'Vui lòng truyền đầy đủ productId và quantity!',
      });
    }

    final idx = cartDb.indexWhere((e) => e['productId'] == productId);
    if (idx == -1) {
      return _jsonResponse(404, {
        'success': false,
        'message': 'Sản phẩm ID $productId không có trong giỏ hàng',
      });
    }

    if (quantity <= 0) {
      cartDb.removeAt(idx);
    } else {
      cartDb[idx]['quantity'] = quantity;
    }

    return _jsonResponse(
      200,
      _buildCartPayload(message: 'Đã cập nhật số lượng giỏ hàng'),
    );
  });

  // ---------------- 8. API XÓA KHỎI GIỎ HÀNG ----------------
  router.delete('/api/cart/<productId>', (Request request, String productId) {
    final idx = cartDb.indexWhere((e) => e['productId'] == productId);
    if (idx == -1) {
      return _jsonResponse(404, {
        'success': false,
        'message': 'Sản phẩm ID $productId không có trong giỏ hàng',
      });
    }

    cartDb.removeAt(idx);
    return _jsonResponse(
      200,
      _buildCartPayload(message: 'Đã xóa sản phẩm khỏi giỏ hàng'),
    );
  });

  // ---------------- 9. API THANH TOÁN GIỎ HÀNG ----------------
  router.post('/api/cart/checkout', (Request request) {
    if (cartDb.isEmpty) {
      return _jsonResponse(400, {
        'success': false,
        'message': 'Giỏ hàng đang trống, không thể thanh toán!',
      });
    }

    cartDb.clear();
    return _jsonResponse(
      200,
      _buildCartPayload(message: 'Thanh toán thành công!'),
    );
  });

  // Middleware log request + xử lý CORS + bắt lỗi JSON
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware((Handler innerHandler) {
        return (Request request) async {
          if (request.method == 'OPTIONS') {
            return _jsonResponse(200, {'status': 'ok'});
          }
          try {
            return await innerHandler(request);
          } on FormatException catch (e) {
            return _jsonResponse(400, {
              'success': false,
              'message': 'Dữ liệu JSON không hợp lệ: ${e.message}',
            });
          } catch (e) {
            return _jsonResponse(500, {
              'success': false,
              'message': 'Lỗi hệ thống: $e',
            });
          }
        };
      })
      .addHandler(router.call);

  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('Server API ShopEasy đang chạy tại: http://localhost:${server.port}');
  print('Truy cập từ điện thoại cùng Wi-Fi: http://10.14.135.225:${server.port}');
}