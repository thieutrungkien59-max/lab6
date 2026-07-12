import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryHiveService {
  static const String boxName = 'categories';
  static Box get _box {
    return Hive.box(boxName);
  }

  // ========================= // CREATE // =========================
  static Future<void> insert(Category category) async {
    await _box.put(category.id, category.toMap());
  }

  // ========================= // READ // =========================
  static List<Category> getAll() {
    return _box.values.map((item) {
      return Category.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  // ========================= // GET BY ID // =========================
  static Category? getById(int id) {
    final data = _box.get(id);
    if (data == null) {
      return null;
    }
    return Category.fromMap(Map<String, dynamic>.from(data));
  }

  // ========================= // UPDATE // =========================
  static Future<void> update(Category category) async {
    await _box.put(category.id, category.toMap());
  }

  // ========================= // DELETE // =========================
  static Future<void> delete(int id) async {
    await _box.delete(id);
  }

  // ========================= // AUTO ID // =========================
  static int getNextId() {
    if (_box.isEmpty) {
      return 1;
    }
    List<Category> categories = getAll();
    int maxId = categories
        .map((category) => category.id)
        .reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}
