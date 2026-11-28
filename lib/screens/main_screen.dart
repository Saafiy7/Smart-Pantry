import 'package:flutter/material.dart';

import 'home/home_screen.dart';
import 'my_products/my_products_screen.dart';
import 'shopping_list/shopping_list_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String _productsStatus = 'All';
  int _productsVersion = 0;

  void _goToTab(int index) {
    setState(() {
      if (index == 1 && _currentIndex != 1 && _productsStatus != 'All') {
        _productsStatus = 'All';
        _productsVersion++;
      }
      _currentIndex = index;
    });
  }

  void _seeAllExpiring() {
    setState(() {
      _productsStatus = 'Expiring soon';
      _productsVersion++;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onSeeAllProducts: _seeAllExpiring,
        onOpenShoppingList: () => _goToTab(2),
      ),
      MyProductsScreen(
        key: ValueKey(_productsVersion),
        initialStatus: _productsStatus,
      ),
      const ShoppingListScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Shopping',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}