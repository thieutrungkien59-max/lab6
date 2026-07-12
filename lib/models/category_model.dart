class Category {
  final int id;
  final String name;
  final String image;

  Category({required this.id, required this.name, required this.image});

  // Dùng cho dữ liệu JSON (cũ)
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'], 
      name: json['name'], 
      image: json['img'] ?? ''
    );
  }

  // THÊM: Dùng để lấy dữ liệu từ Hive lên
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      image: map['image'] ?? '',
    );
  }

  // THÊM: Dùng để đẩy dữ liệu vào Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
    };
  }
}