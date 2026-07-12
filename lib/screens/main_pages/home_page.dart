import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/banner_widget.dart'; // Sử dụng lại widget Banner của ní
import '../firebases/productfb_page.dart'; // Chuyển trang sản phẩm khi bấm vào danh mục

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CollectionReference _categoriesRef = FirebaseFirestore.instance.collection('categories');

  // Danh sách hình ảnh banner mẫu
  final List<String> mockBanners = [
    'https://cdn.tgdd.vn/hoi-dap/1421397/top-7-laptop-gaming-dat-nhat-manh-nhat-tai-the-gioi-di-dong-1-800x450.jpg'
    'https://cdn-media.sforum.vn/storage/app/media/nhattruong/galaxy-s26-co-may-mau-thumb.jpg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcROh30xhr1ebI805wk_tgZh-eieD1V1nGRKfMvAjKtxjQHogDfY445G8Oc&s=10'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            // 1. BANNER CHẠY TỰ ĐỘNG (Sử dụng widget carousel có sẵn của ní)
            BannerCarousel(banners: mockBanners),
            
            const SizedBox(height: 25),
            
            // Tiêu đề phần Danh mục
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Danh Mục Nổi Bật',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            
            const SizedBox(height: 15),

            // 2. LƯỚI DANH MỤC THỜI TRANG (Kéo Realtime từ Firebase giống như tab Category)
            StreamBuilder(
              stream: _categoriesRef.snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
                if (streamSnapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (streamSnapshot.hasError || !streamSnapshot.hasData) {
                  return const Center(child: Text('Lỗi tải danh mục.'));
                }

                final docs = streamSnapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        'Chưa có danh mục nào. Hãy thêm ở tab Quản lý nhé!',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                        textAlign: TextAlign.center
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true, // Ép GridView cuộn chung với SingleChildScrollView
                  physics: const NeverScrollableScrollPhysics(), // Tắt cuộn độc lập
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,         // Hàng ngang có 3 cột nhỏ gọn xinh xắn
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,     // Tỷ lệ vừa chữ vừa hình gọn gàng
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final DocumentSnapshot documentSnapshot = docs[index];
                    final data = documentSnapshot.data() as Map<String, dynamic>;
                    final String name = data['name'] ?? 'Không tên';
                    final String imageUrl = data.containsKey('image') ? data['image'] : '';

                    return GestureDetector(
                      onTap: () {
                        // BẤM VÀO SẼ MỞ TRANG SẢN PHẨM VÀ TỰ ĐỘNG LỌC THEO DANH MỤC ĐÓ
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
                      child: Column(
                        children: [
                          // Hình tròn danh mục bo góc cực nghệ
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: ClipOval(
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.category, size: 30, color: Colors.orange),
                                      )
                                    : Container(
                                        color: Colors.orange[50],
                                        child: const Icon(Icons.category, size: 30, color: Colors.orange),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Tên danh mục rút gọn tránh tràn chữ
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}