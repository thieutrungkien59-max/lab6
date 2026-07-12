import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Thêm dòng này
import 'firebase_options.dart';
import 'screens/auth_pages/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Khởi tạo Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Khởi tạo Hive (Tuần 7)
  await Hive.initFlutter();
  await Hive.openBox('categories'); // Mở hộp chứa danh mục
  await Hive.openBox('products');
  await Hive.openBox('cart');
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SlashPage(),
    );
  }
}