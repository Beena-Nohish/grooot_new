// lib/screens/products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../services/app_provider.dart';
import '../models/product_model.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final categories = provider.categories;
        var products = provider.getProductsByCategory(_selectedCategory);
        if (_searchQuery.isNotEmpty) {
          products = products.where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.brand.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
        }

        return Scaffold(
          backgroundColor: AppTheme.bgGrey,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('My Products',
                            style: GoogleFonts.inter(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/add-product'),
                        icon: const Icon(Icons.add, color: AppTheme.primary),
                        label: const Text('Add', style: TextStyle(color: AppTheme.primary)),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search, color: AppTheme.textGrey),
                            hintText: 'Search products...',
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.tune, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Category chips
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (_, i) {
                      final cat = categories[i];
                      final sel = cat == _selectedCategory;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? AppTheme.textDark : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(cat,
                              style: TextStyle(
                                  color: sel ? Colors.white : AppTheme.textGrey,
                                  fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                                  fontSize: 13)),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('📦', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text('No products yet',
                                  style: TextStyle(color: AppTheme.textGrey,
                                      fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () => Navigator.pushNamed(context, '/add-product'),
                                style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(160, 44)),
                                child: const Text('Add Product'),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.78,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: products.length,
                          itemBuilder: (_, i) => _ProductCard(product: products[i]),
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppTheme.primary,
            onPressed: () => Navigator.pushNamed(context, '/add-product'),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final stockStatus = product.stockStatus;
    final bgColors = {
      'ok': const Color(0xFFEEF7F1),
      'low': const Color(0xFFFFFBEB),
      'out': const Color(0xFFFEF2F2),
    };

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/add-product', arguments: product),
      child: Container(
        decoration: BoxDecoration(
          color: bgColors[stockStatus] ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: product.imageUrl != null
                        ? Image.network(product.imageUrl!,
                            fit: BoxFit.cover, width: double.infinity)
                        : Text(_categoryEmoji(product.category),
                            style: const TextStyle(fontSize: 48)),
                  ),
                  Positioned(
                    bottom: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: stockStatus == 'out'
                            ? AppTheme.error.withOpacity(0.15)
                            : stockStatus == 'low'
                                ? AppTheme.warning.withOpacity(0.15)
                                : AppTheme.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        stockStatus == 'out'
                            ? 'Out'
                            : stockStatus == 'low'
                                ? '${product.stock} left'
                                : '${product.stock} in stock',
                        style: TextStyle(
                          color: stockStatus == 'out'
                              ? AppTheme.error
                              : stockStatus == 'low'
                                  ? AppTheme.warning
                                  : AppTheme.success,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(product.brand,
                      style: TextStyle(
                          color: AppTheme.textGrey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('₹${product.price.toInt()}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      if (product.comparePrice != null) ...[
                        const SizedBox(width: 6),
                        Text('₹${product.comparePrice!.toInt()}',
                            style: TextStyle(
                                color: AppTheme.textGrey,
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough)),
                      ],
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

  String _categoryEmoji(String category) {
    switch (category) {
      case 'Staples': return '🌾';
      case 'Snacks': return '🍫';
      case 'Beverages': return '☕';
      case 'Household': return '🧴';
      default: return '📦';
    }
  }
}
