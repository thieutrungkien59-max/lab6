import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'productfb_page.dart'; // Import để chuyển trang sản phẩm

class CategoryFbPage extends StatefulWidget {
  const CategoryFbPage({super.key});

  @override
  State<CategoryFbPage> createState() => _CategoryFbPageState();
}

class _CategoryFbPageState extends State<CategoryFbPage> {
  final CollectionReference _categoriesRef =
      FirebaseFirestore.instance.collection('categories');
      
  String searchQuery = ""; // Biến lưu từ khóa tìm kiếm

  // Form Thêm/Sửa Danh Mục (Dialog)
  Future<void> _showCategoryDialog([DocumentSnapshot? documentSnapshot]) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController imageController = TextEditingController();

    // Nếu là chế độ Sửa (Update), nạp dữ liệu cũ vào form
    if (documentSnapshot != null) {
      nameController.text = documentSnapshot['name'] ?? '';
      var data = documentSnapshot.data() as Map<String, dynamic>;
      if (data.containsKey('image')) {
        imageController.text = data['image'] ?? '';
      }
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(documentSnapshot == null ? 'Thêm Danh Mục' : 'Sửa Danh Mục'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên danh mục',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(
                    labelText: 'URL Hình ảnh',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.image),
                  ),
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
                final String name = nameController.text.trim();
                final String image = imageController.text.trim();
                
                if (name.isNotEmpty) {
                  if (documentSnapshot == null) {
                    // Chức năng Thêm (Create)
                    await _categoriesRef.add({
                      'name': name,
                      'image': image,
                      'createdAt': FieldValue.serverTimestamp() // Sắp xếp theo thời gian tạo
                    });
                  } else {
                    // Chức năng Sửa (Update)
                    await _categoriesRef.doc(documentSnapshot.id).update({
                      'name': name,
                      'image': image,
                    });
                  }
                  if (context.mounted) Navigator.pop(context);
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

  // Chức năng Xóa (Delete)
  Future<void> _deleteCategory(String id) async {
    await _categoriesRef.doc(id).delete();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa danh mục thành công!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // ---------------------------------
          // 1. THANH TÌM KIẾM (SEARCH BAR)
          // ---------------------------------
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm danh mục...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // ---------------------------------
          // 2. DANH SÁCH CATEGORY (GRIDVIEW LƯỚI CHI TIẾT)
          // ---------------------------------
          Expanded(
            child: StreamBuilder(
              stream: _categoriesRef.orderBy('createdAt', descending: true).snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
                if (streamSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (streamSnapshot.hasError) {
                  return const Center(child: Text('Đã xảy ra lỗi khi tải dữ liệu.'));
                }
                
                var docs = streamSnapshot.data!.docs;
                
                // Xử lý bộ lọc tìm kiếm realtime
                if (searchQuery.isNotEmpty) {
                  docs = docs.where((doc) {
                    final name = doc['name'].toString().toLowerCase();
                    return name.contains(searchQuery);
                  }).toList();
                }

                if (docs.isEmpty) {
                  return const Center(child: Text('Không tìm thấy danh mục nào.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,          // Chia làm 2 cột sang chảnh
                    crossAxisSpacing: 12,       // Khoảng cách ngang
                    mainAxisSpacing: 12,        // Khoảng cách dọc
                    childAspectRatio: 0.85,     // Tỷ lệ khung hình của Thẻ
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final DocumentSnapshot documentSnapshot = docs[index];
                    final data = documentSnapshot.data() as Map<String, dynamic>;
                    final String name = data['name'] ?? 'Không tên';
                    final String imageUrl = data.containsKey('image') ? data['image'] : '';

                    return GestureDetector(
                      onTap: () {
                        // BẤM VÀO SẼ CHUYỂN THẲNG QUA TRANG SẢN PHẨM CỦA DANH MỤC ĐÓ
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductFbPage(
                              filterCategoryId: documentSnapshot.id,
                              categoryName: name,
                            ),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Hiển thị hình ảnh
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                                      )
                                    : Container(
                                        color: Colors.blue[50],
                                        child: const Icon(Icons.category, size: 50, color: Colors.blue),
                                      ),
                              ),
                            ),
                            // Hiển thị Tên và Menu quản lý (Sửa/Xóa)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // Menu dạng Popup Button nhỏ gọn thời thượng
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _showCategoryDialog(documentSnapshot);
                                      } else if (value == 'delete') {
                                        // Hiện Dialog xác nhận xóa danh mục
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Xác nhận xóa'),
                                            content: const Text('Bạn có chắc muốn xóa danh mục này?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text('Hủy'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  _deleteCategory(documentSnapshot.id);
                                                },
                                                child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                    },
                                    itemBuilder: (BuildContext context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit, color: Colors.orange, size: 20),
                                            SizedBox(width: 8),
                                            Text('Sửa'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, color: Colors.red, size: 20),
                                            SizedBox(width: 8),
                                            Text('Xóa'),
                                          ],
                                        ),
                                      ),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}