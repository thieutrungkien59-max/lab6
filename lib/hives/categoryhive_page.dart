import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../services/category_hive_service.dart';
import 'producthive_page.dart'; // Import để bấm vào chuyển qua trang sản phẩm

class CategoryHivePage extends StatefulWidget {
  const CategoryHivePage({super.key});
  @override
  State<CategoryHivePage> createState() => _CategoryHivePageState();
}

class _CategoryHivePageState extends State<CategoryHivePage> {
  List<Category> categories = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void loadCategories() {
    setState(() {
      categories = CategoryHiveService.getAll();
    });
  }

  Future<void> showCategoryDialog([Category? category]) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController imageController = TextEditingController(); // Thêm ô nhập ảnh

    if (category != null) {
      nameController.text = category.name;
      imageController.text = category.image;
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(category == null ? 'Thêm Danh Mục (Hive)' : 'Sửa Danh Mục'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên danh mục', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'URL Hình ảnh', border: OutlineInputBorder(), prefixIcon: Icon(Icons.image)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                String name = nameController.text.trim();
                String image = imageController.text.trim();

                if (name.isNotEmpty) {
                  if (category == null) {
                    Category newCategory = Category(id: CategoryHiveService.getNextId(), name: name, image: image);
                    await CategoryHiveService.insert(newCategory);
                  } else {
                    Category updateCategory = Category(id: category.id, name: name, image: image);
                    await CategoryHiveService.update(updateCategory);
                  }
                  if (context.mounted) Navigator.pop(context);
                  loadCategories();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Lưu', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void deleteCategory(int id) async {
    await CategoryHiveService.delete(id);
    loadCategories();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa thành công!')));
  }

  @override
  Widget build(BuildContext context) {
    // Xử lý lọc danh mục khi search
    List<Category> displayedCategories = categories;
    if (searchQuery.isNotEmpty) {
      displayedCategories = displayedCategories.where((c) => c.name.toLowerCase().contains(searchQuery)).toList();
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCategoryDialog(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // THANH TÌM KIẾM
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm danh mục...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                filled: true, fillColor: Colors.grey[200],
              ),
            ),
          ),
          // DANH SÁCH DẠNG LƯỚI
          Expanded(
            child: displayedCategories.isEmpty
                ? const Center(child: Text('Chưa có danh mục nào.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85,
                    ),
                    itemCount: displayedCategories.length,
                    itemBuilder: (context, index) {
                      Category category = displayedCategories[index];
                      
                      return GestureDetector(
                        onTap: () {
                          // BẤM VÀO THẺ ĐỂ CHUYỂN SANG SẢN PHẨM HIVE
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductHivePage(filterCategoryId: category.id, categoryName: category.name),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  child: category.image.isNotEmpty
                                      ? Image.network(category.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 50, color: Colors.grey))
                                      : Container(color: Colors.blue[50], child: const Icon(Icons.category, size: 50, color: Colors.blue)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') showCategoryDialog(category);
                                        else if (value == 'delete') {
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Xác nhận xóa'),
                                              content: Text('Bạn có chắc muốn xóa ${category.name}?'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    deleteCategory(category.id);
                                                  },
                                                  child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                                                ),
                                              ],
                                            )
                                          );
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, color: Colors.orange, size: 20), SizedBox(width: 8), Text('Sửa')])),
                                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text('Xóa')])),
                                      ],
                                      icon: const Icon(Icons.more_vert, size: 20),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}