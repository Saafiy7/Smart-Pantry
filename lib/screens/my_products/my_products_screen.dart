import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_pantry/core/theme/app_colors.dart';
import 'package:smart_pantry/providers/inventory_provider.dart';
import 'package:smart_pantry/widgets/product_card.dart';
import 'package:smart_pantry/screens/product_details/product_details_screen.dart';
import 'package:smart_pantry/screens/add_product/add_product_screen.dart';
import 'package:smart_pantry/models/product.dart';
import 'package:smart_pantry/services/storage_service.dart';

class MyProductsScreen extends StatefulWidget {
  final String initialStatus;

  const MyProductsScreen({super.key, this.initialStatus = 'All'});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  static const List<String> _categories = [
    'All',
    'Dairy',
    'Fruits & Vegetables',
    'Meat & Fish',
    'Drinks',
    'Pantry',
    'Other',
  ];
  static const List<String> _statuses = [
    'All',
    'Expired',
    'Expiring soon',
    'Use soon',
    'Fresh',
  ];

  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'All';
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _chipRow(
    List<String> options,
    String selected,
    void Function(String) onSelected,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option),
              selected: selected == option,
              selectedColor: AppColors.lightGreen,
              onSelected: (_) => onSelected(option),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final products = context.watch<InventoryProvider>().products;

    final filtered = products.where((product) {
      final matchesName = product.name.toLowerCase().contains(
        _query.toLowerCase(),
      );
      final matchesCategory =
          _category == 'All' || product.category == _category;
      final matchesStatus =
          _status == 'All' ||
          (_status == 'Expiring soon'
              ? product.isExpiringSoon
              : product.statusLabel == _status);
      return matchesName && matchesCategory && matchesStatus;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newProduct = await Navigator.push<Product>(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );
          if (newProduct != null && context.mounted) {
            context.read<InventoryProvider>().addProduct(newProduct);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Products', style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Manage your food inventory', style: textTheme.bodySmall),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                            });
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Category', style: textTheme.bodySmall),
              const SizedBox(height: 4),
              _chipRow(_categories, _category, (value) {
                setState(() {
                  _category = value;
                });
              }),
              const SizedBox(height: 8),
              Text('Expiration', style: textTheme.bodySmall),
              const SizedBox(height: 4),
              _chipRow(_statuses, _status, (value) {
                setState(() {
                  _status = value;
                });
              }),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          products.isEmpty
                              ? 'No products yet. Add one to start tracking your inventory.'
                              : 'No products match your search or filters.',
                          style: textTheme.bodySmall,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ProductCard(
                              product: product,
                              onTap: () {
                                StorageService().saveLastViewed(product.name);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ProductDetailsScreen(product: product),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
