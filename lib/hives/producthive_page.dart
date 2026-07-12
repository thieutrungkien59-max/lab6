import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../services/product_hive_service.dart';
import '../../services/category_hive_service.dart';
import '../screens/firebases/product_detail_page.dart'; // Tái sử dụng Popup của Firebase

class ProductHivePage extends StatefulWidget {
  final int? filterCategoryId; 
  final String? categoryName;

  const ProductHivePage({super.key, this.filterCategoryId, this.categoryName});

  @override
  State<ProductHivePage> createState() => _ProductHivePageState();
}

class _ProductHivePageState extends State<ProductHivePage> {
  List<Product> products = [];
  List<Category> categories = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    setState(() {
      categories = CategoryHiveService.getAll();
      products = ProductHiveService.getAll();
      
      // Nếu có truyền filterCategoryId thì tiến hành lọc sản phẩm
      if (widget.filterCategoryId != null) {
        products = products.where((p) => p.categoryId == widget.filterCategoryId).toList();
      }
    });
  }

  Future<void> showProductDialog([Product? product]) async {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final imageController = TextEditingController(text: product?.image ?? '');
    int? selectedCategoryId = product?.categoryId ?? widget.filterCategoryId;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(product == null ? 'Thêm Sản Phẩm (Hive)' : 'Sửa Sản Phẩm'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên sản phẩm', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Giá sản phẩm', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: imageController, decoration: const InputDecoration(labelText: 'URL Hình ảnh', border: OutlineInputBorder())),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      hint: const Text('Chọn danh mục'),
                      items: categories.map((cat) => DropdownMenuItem<int>(value: cat.id, child: Text(cat.name))).toList(),
                      onChanged: (value) => setStateDialog(() => selectedCategoryId = value),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () async {
                    String name = nameController.text.trim();
                    double? price = double.tryParse(priceController.text.trim());
                    String image = imageController.text.trim();

                    if (name.isNotEmpty && price != null && selectedCategoryId != null) {
                      if (product == null) {
                        Product newProduct = Product(
                          id: ProductHiveService.getNextId(),
                          name: name, price: price, image: image, description: '', categoryId: selectedCategoryId!
                        );
                        await ProductHiveService.insert(newProduct);
                      } else {
                        Product updatedProduct = Product(
                          id: product.id, name: name, price: price, image: image, description: product.description, categoryId: selectedCategoryId!
                        );
                        await ProductHiveService.update(updatedProduct);
                      }
                      if (context.mounted) Navigator.pop(context);
                      loadData();
                    }
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void deleteProduct(int id) async {
    await ProductHiveService.delete(id);
    loadData();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa thành công!')));
  }

  @override
  Widget build(BuildContext context) {
    final bool isFiltered = widget.filterCategoryId != null;

    // Xử lý tìm kiếm
    List<Product> displayedProducts = products;
    if (searchQuery.isNotEmpty) {
      displayedProducts = displayedProducts.where((p) => p.name.toLowerCase().contains(searchQuery)).toList();
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: isFiltered ? AppBar(title: Text(widget.categoryName ?? 'Sản phẩm Hive'), backgroundColor: Colors.blue) : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductDialog(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                filled: true, fillColor: Colors.grey[200],
              ),
            ),
          ),
          Expanded(
            child: displayedProducts.isEmpty
                ? const Center(child: Text('Chưa có sản phẩm nào.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: displayedProducts.length,
                    itemBuilder: (context, index) {
                      final product = displayedProducts[index];
                      final String formattedPrice = '${product.price.toStringAsFixed(0).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.')} ₫';

                      return InkWell(
                        onTap: () {
                          // TÁI SỬ DỤNG POPUP CHI TIẾT TỪ FIREBASE
                          Map<String, dynamic> dataPopup = {
                            'name': product.name,
                            'price': product.price,
                            'image': product.image,
                            'categoryId': 'hive_bypass', // Đánh lừa để tránh lỗi Firebase
                          };
                          showDialog(
                            context: context,
                            builder: (_) => ProductDetailPage(productData: dataPopup),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), bottomLeft: Radius.circular(15)),
                                child: product.image.isNotEmpty
                                    ? Image.network(product.image, width: 100, height: 100, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 100, height: 100, color: Colors.grey[300], child: const Icon(Icons.image)))
                                    : Container(width: 100, height: 100, color: Colors.blue[50], child: const Icon(Icons.inventory_2, color: Colors.blue)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 8),
                                    Text(formattedPrice, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') showProductDialog(product);
                                  else if (value == 'delete') deleteProduct(product.id);
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, color: Colors.orange), SizedBox(width: 8), Text('Sửa')])),
                                  const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Xóa')])),
                                ],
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