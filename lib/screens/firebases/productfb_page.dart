import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'product_detail_page.dart';

class ProductFbPage extends StatefulWidget {
  final String? filterCategoryId; 
  final String? categoryName;     

  const ProductFbPage({super.key, this.filterCategoryId, this.categoryName});

  @override
  State<ProductFbPage> createState() => _ProductFbPageState();
}

class _ProductFbPageState extends State<ProductFbPage> {
  final CollectionReference _productsRef = FirebaseFirestore.instance.collection('products');
  final CollectionReference _categoriesRef = FirebaseFirestore.instance.collection('categories');

  String searchQuery = ""; 

  Future<void> _showProductDialog([DocumentSnapshot? documentSnapshot]) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController imageController = TextEditingController();
    String? selectedCategoryId = widget.filterCategoryId; 

    if (documentSnapshot != null) {
      final data = documentSnapshot.data() as Map<String, dynamic>;
      nameController.text = data['name'] ?? '';
      priceController.text = data['price']?.toString() ?? '';
      if (data.containsKey('image')) {
        imageController.text = data['image'];
      }
      selectedCategoryId = data['categoryId'];
    }

    QuerySnapshot categoriesSnapshot = await _categoriesRef.get();
    List<DropdownMenuItem<String>> categoryItems = categoriesSnapshot.docs.map((doc) {
      return DropdownMenuItem<String>(
        value: doc.id,
        child: Text(doc['name']),
      );
    }).toList();

    if (context.mounted) {
      await showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                title: Text(documentSnapshot == null ? 'Thêm Sản Phẩm' : 'Sửa Sản Phẩm'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Tên sản phẩm', prefixIcon: Icon(Icons.shopping_bag)),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Giá sản phẩm (VNĐ)', prefixIcon: Icon(Icons.money)),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: imageController,
                        decoration: const InputDecoration(labelText: 'URL Hình ảnh', prefixIcon: Icon(Icons.image)),
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        value: selectedCategoryId,
                        hint: const Text('Chọn danh mục'),
                        items: categoryItems,
                        onChanged: (value) {
                          setStateDialog(() {
                            selectedCategoryId = value;
                          });
                        },
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.category), border: OutlineInputBorder()),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                  ElevatedButton(
                    onPressed: () async {
                      final String name = nameController.text.trim();
                      final double? price = double.tryParse(priceController.text.trim());
                      final String image = imageController.text.trim();

                      if (name.isNotEmpty && price != null && selectedCategoryId != null) {
                        if (documentSnapshot == null) {
                          await _productsRef.add({
                            'name': name,
                            'price': price,
                            'image': image,
                            'categoryId': selectedCategoryId,
                            'createdAt': FieldValue.serverTimestamp()
                          });
                        } else {
                          await _productsRef.doc(documentSnapshot.id).update({
                            'name': name,
                            'price': price,
                            'image': image,
                            'categoryId': selectedCategoryId,
                          });
                        }
                        if (context.mounted) Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Vui lòng điền đủ thông tin!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Text('Lưu', style: TextStyle(color: Colors.white)),
                  ),
                ],
              );
            },
          );
        },
      );
    }
  }

  Future<void> _deleteProduct(String id) async {
    await _productsRef.doc(id).delete();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa sản phẩm thành công!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFiltered = widget.filterCategoryId != null;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: isFiltered 
          ? AppBar(
              title: Text(widget.categoryName ?? 'Sản phẩm'),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ) 
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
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
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                filled: true, fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: _productsRef.orderBy('createdAt', descending: true).snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
                if (streamSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (streamSnapshot.hasError) {
                  return const Center(child: Text('Đã xảy ra lỗi khi tải dữ liệu.'));
                }

                var docs = streamSnapshot.data!.docs;

                if (isFiltered) {
                  docs = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['categoryId'] == widget.filterCategoryId;
                  }).toList();
                }

                if (searchQuery.isNotEmpty) {
                  docs = docs.where((doc) {
                    final name = doc['name'].toString().toLowerCase();
                    return name.contains(searchQuery);
                  }).toList();
                }

                if (docs.isEmpty) {
                  return const Center(child: Text('Không tìm thấy sản phẩm nào.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final DocumentSnapshot documentSnapshot = docs[index];
                    final data = documentSnapshot.data() as Map<String, dynamic>;
                    final String name = data['name'] ?? 'Không tên';
                    final double price = (data['price'] ?? 0).toDouble();
                    final String imageUrl = data.containsKey('image') ? data['image'] : '';

                    // 🔥 FORMAT TIỀN VIỆT NAM ĐỒNG CHO DANH SÁCH (VD: 1.500.000 ₫)
                    final String formattedPrice = '${price.toStringAsFixed(0).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.')} ₫';
                    return InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => ProductDetailPage(productData: data),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), bottomLeft: Radius.circular(15)),
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl, width: 100, height: 100, fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Container(width: 100, height: 100, color: Colors.grey[300], child: const Icon(Icons.image_not_supported, color: Colors.grey)),
                                    )
                                  : Container(width: 100, height: 100, color: Colors.orange[50], child: const Icon(Icons.shopping_bag, size: 40, color: Colors.orange)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 8),
                                  
                                  // HIỂN THỊ TIỀN VIỆT Ở ĐÂY
                                  Text(formattedPrice, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showProductDialog(documentSnapshot);
                                } else if (value == 'delete') {
                                  _deleteProduct(documentSnapshot.id);
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, color: Colors.orange, size: 20), SizedBox(width: 8), Text('Sửa')])),
                                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text('Xóa')])),
                              ],
                              icon: const Icon(Icons.more_vert),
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