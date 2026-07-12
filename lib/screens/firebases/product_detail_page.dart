import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/cart_hive_service.dart'; // Import service giỏ hàng Hive

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> productData;

  const ProductDetailPage({super.key, required this.productData});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final CollectionReference _categoriesRef = FirebaseFirestore.instance.collection('categories');
  String categoryName = "Đang tải...";

  @override
  void initState() {
    super.initState();
    _loadCategoryName();
  }

  Future<void> _loadCategoryName() async {
    // Xử lý riêng cho Hive để không bị báo lỗi thiếu kết nối Firebase
    if (widget.productData['categoryId'] == 'hive_bypass') {
      if (mounted) setState(() => categoryName = "Sản phẩm Local (Hive)");
      return;
    }

    if (widget.productData['categoryId'] != null) {
      try {
        DocumentSnapshot catDoc = await _categoriesRef.doc(widget.productData['categoryId']).get();
        if (catDoc.exists && mounted) {
          setState(() {
            categoryName = catDoc['name'] ?? "Không rõ";
          });
        }
      } catch (e) {
        if (mounted) setState(() => categoryName = "Không rõ");
      }
    } else {
      if (mounted) setState(() => categoryName = "Không rõ");
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = widget.productData['name'] ?? 'Không tên';
    final double price = (widget.productData['price'] ?? 0).toDouble();
    final String imageUrl = widget.productData['image'] ?? '';

    // FORMAT TIỀN VIỆT NAM ĐỒNG (VD: 1.000.000 ₫)
    final String formattedPrice = '${price.toStringAsFixed(0).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.')} ₫';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nút Tắt (X)
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            
            // HÌNH ẢNH SẢN PHẨM (BoxFit.contain giữ nguyên tỷ lệ, không bị xén)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      height: 220,
                      fit: BoxFit.contain, // Thu nhỏ vừa khung
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.grey[100],
                        child: const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
                      ),
                    )
                  : Container(
                      height: 200,
                      color: Colors.orange[50],
                      child: const Icon(Icons.shopping_bag, size: 80, color: Colors.orange),
                    ),
            ),
            
            // THÔNG TIN CHI TIẾT VÀ NÚT BẤM
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  
                  // Giá tiền VNĐ
                  Text(
                    formattedPrice,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  
                  Text(
                    'Phân loại: $categoryName',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 25),
                  
                  // NÚT THÊM VÀO GIỎ & MUA NGAY
                  Row(
                    children: [
                      // Nút Thêm vào giỏ
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await CartHiveService.addToCart(widget.productData);
                            if (context.mounted) {
                              Navigator.pop(context); // Đóng popup
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Đã thêm "$name" vào giỏ!'), backgroundColor: Colors.orange),
                              );
                            }
                          },
                          icon: const Icon(Icons.add_shopping_cart, color: Colors.orange),
                          label: const Text('THÊM', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.orange),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Nút Mua ngay
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await CartHiveService.addToCart(widget.productData); 
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Đã chuyển đến giỏ hàng!'), backgroundColor: Colors.green),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 2,
                          ),
                          child: const Text('MUA NGAY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}