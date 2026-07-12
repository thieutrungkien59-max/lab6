import 'package:hive/hive.dart';

class CartHiveService {
  static const String boxName = 'cart';
  static Box get _box => Hive.box(boxName);

  // Lấy toàn bộ sản phẩm trong giỏ
  static List<Map<String, dynamic>> getAllCartItems() {
    return _box.keys.map((key) {
      final item = Map<String, dynamic>.from(_box.get(key));
      item['key'] = key; // Giữ lại key của Hive để lát xóa/sửa cho dễ
      return item;
    }).toList();
  }

  // Thêm vào giỏ hàng
  static Future<void> addToCart(Map<String, dynamic> product) async {
    final String name = product['name'] ?? 'Không tên';
    
    // Kiểm tra xem món này đã có trong giỏ chưa
    dynamic existingKey;
    Map<String, dynamic>? existingItem;
    
    for (var key in _box.keys) {
      var item = Map<String, dynamic>.from(_box.get(key));
      if (item['name'] == name) {
        existingKey = key;
        existingItem = item;
        break;
      }
    }

    if (existingKey != null && existingItem != null) {
      // Nếu có rồi thì tăng số lượng lên 1
      existingItem['quantity'] = (existingItem['quantity'] ?? 1) + 1;
      await _box.put(existingKey, existingItem);
    } else {
      // Nếu chưa có thì tạo mới với số lượng = 1
      final newItem = {
        'name': name,
        'price': (product['price'] ?? 0).toDouble(),
        'image': product['image'] ?? '',
        'quantity': 1,
      };
      await _box.add(newItem); // Dùng add để Hive tự sinh ID
    }
  }

  // Cập nhật số lượng (+ / -)
  static Future<void> updateQuantity(dynamic key, int newQuantity) async {
    if (newQuantity <= 0) {
      await _box.delete(key);
    } else {
      var item = Map<String, dynamic>.from(_box.get(key));
      item['quantity'] = newQuantity;
      await _box.put(key, item);
    }
  }

  // Xóa 1 món khỏi giỏ
  static Future<void> deleteItem(dynamic key) async {
    await _box.delete(key);
  }

  // Xóa sạch giỏ hàng (khi đặt hàng xong)
  static Future<void> clearCart() async {
    await _box.clear();
  }
}