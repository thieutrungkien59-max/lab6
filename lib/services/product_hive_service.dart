import 'package:hive/hive.dart';
import '../models/product_model.dart';

class ProductHiveService {
  static const String boxName = 'products';
  static Box get _box => Hive.box(boxName);

  // THÊM SẢN PHẨM
  static Future<void> insert(Product product) async {
    // Lưu theo đúng format key của Product.fromJson
    await _box.put(product.id, {
      'id': product.id,
      'name': product.name,
      'price': product.price,
      'img': product.image,
      'des': product.description,
      'catId': product.categoryId,
    });
  }

  // LẤY DANH SÁCH
  static List<Product> getAll() {
    return _box.values.map((item) {
      final map = Map<String, dynamic>.from(item);
      return Product.fromJson(map);
    }).toList();
  }

  // CẬP NHẬT
  static Future<void> update(Product product) async {
    await insert(product);
  }

  // XÓA
  static Future<void> delete(int id) async {
    await _box.delete(id);
  }

  // TẠO ID TỰ ĐỘNG
  static int getNextId() {
    if (_box.isEmpty) return 1;
    List<Product> products = getAll();
    int maxId = products.map((p) => p.id).reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}