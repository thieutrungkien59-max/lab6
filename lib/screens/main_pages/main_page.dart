import 'package:flutter/material.dart';

import '../../screens/widgets/nav_widget.dart';
import '../../screens/widgets/drawer_widget.dart';
import '../../screens/main_pages/history_page.dart';
import '../../screens/main_pages/home_page.dart';
import '../../screens/main_pages/profile_page.dart';
import '../../screens/main_pages/setting_page.dart';
import '../../screens/firebases/categoryfb_page.dart';
import '../../screens/firebases/productfb_page.dart';
// IMPORT THÊM 2 TRANG HIVE MỚI
import '../../hives/categoryhive_page.dart';
import '../../hives/producthive_page.dart';
import 'cart_page.dart';
import '../../models/menu_item.dart';
import '../../services/auth_service.dart';
import '../auth_pages/login_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 0;
  late Widget currentBody;
  String currentTitle = "Home";

  // CẬP NHẬT MENU THEO ĐÚNG MẪU CỦA CÔ GIÁO
  final List<MenuItemModel> drawerMenus = [
    MenuItemModel(
      title: "Categories Hive",
      icon: Icons.storage,
      route: "/categoriesHive",
    ),
    MenuItemModel(
      title: "Categories Firebase",
      icon: Icons.cloud,
      route: "/categoriesFb",
    ),
    MenuItemModel(
      title: "Products Hive",
      icon: Icons.inventory_2,
      route: "/productsHive",
    ),
    MenuItemModel(
      title: "Products Firebase",
      icon: Icons.shopping_bag,
      route: "/productsFb",
    ),
    MenuItemModel(
      title: "Settings",
      icon: Icons.settings,
      route: "/settings",
    ),
    MenuItemModel(
      title: "About",
      icon: Icons.info,
      route: "/about",
    ),
    MenuItemModel(
      title: "Logout",
      icon: Icons.logout,
      route: "/logout",
    ),
  ];

  @override
  void initState() {
    super.initState();
    currentBody = const HomePage();
  }

  Future<void> logout() async {
    // Xóa trạng thái đăng nhập
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void onBottomNavTap(int index) {
    setState(() {
      currentIndex = index;
      switch (index) {
        case 0:
          currentBody = const HomePage();
          currentTitle = "Home";
          break;
        case 1:
          currentBody = const HistoryPage();
          currentTitle = "History";
          break;
        case 2:
          currentBody = const ProfilePage();
          currentTitle = "Profile";
          break;
        case 3:
          currentBody = const SettingPage();
          currentTitle = "Setting";
          break;
      }
    });
  }

  void onDrawerSelect(MenuItemModel menu) {
    switch (menu.route) {
      case "/categoriesHive":
        setState(() {
          currentIndex = 0; 
          currentBody = const CategoryHivePage();
          currentTitle = "Categories Hive";
        });
        break;
      case "/categoriesFb":
        setState(() {
          currentIndex = 0; 
          currentBody = const CategoryFbPage();
          currentTitle = "Categories Firebase";
        });
        break;
      case "/productsHive":
        setState(() {
          currentIndex = 0; 
          currentBody = const ProductHivePage();
          currentTitle = "Products Hive";
        });
        break;
      case "/productsFb":
        setState(() {
          currentIndex = 0; 
          currentBody = const ProductFbPage();
          currentTitle = "Products Firebase";
        });
        break;
      case "/settings":
        setState(() {
          currentIndex = 0; 
          currentBody = const SettingPage();
          currentTitle = "Settings";
        });
        break;
      case "/about":
        showAboutDialog(
          context: context,
          applicationName: "Shop App Pro",
          applicationVersion: "2.0.0",
          applicationIcon: const Icon(Icons.shopping_cart, size: 50, color: Colors.orange),
          children: const [
            Text("Ứng dụng quản lý cửa hàng tích hợp Firebase và Hive."),
          ]
        );
        break;
      case "/logout":
        Future.delayed(Duration.zero, () {
          logout();
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(currentTitle),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // NÚT GIỎ HÀNG THÊM MỚI Ở ĐÂY NÈ
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
          const SizedBox(width: 8), // Cách lề một chút cho đẹp
        ],
      ),
      drawer: AppDrawer(menus: drawerMenus, onSelect: onDrawerSelect),
      body: currentBody,
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onTap: onBottomNavTap,
      ),
    );
  }
}