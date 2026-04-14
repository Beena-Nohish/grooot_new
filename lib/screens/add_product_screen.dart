// lib/screens/add_product_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../utils/theme.dart';
import '../models/product_model.dart';
import '../services/firebase_service.dart';
import '../services/app_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _comparePriceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _alertCtrl = TextEditingController(text: '5');
  String _category = 'Staples';
  bool _loading = false;
  Product? _editProduct;

  final List<String> _categories = [
    'Staples', 'Snacks', 'Beverages', 'Household', 'Personal Care', 'Dairy', 'Other'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Product && _editProduct == null) {
      _editProduct = args;
      _nameCtrl.text = args.name;
      _brandCtrl.text = args.brand;
      _priceCtrl.text = args.price.toString();
      _comparePriceCtrl.text = args.comparePrice?.toString() ?? '';
      _stockCtrl.text = args.stock.toString();
      _alertCtrl.text = args.alertBelow.toString();
      _category = args.category;
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _stockCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _loading = true);
    final shopId = context.read<AppProvider>().shopId!;

    try {
      final product = Product(
        id: _editProduct?.id ?? '',
        name: _nameCtrl.text.trim(),
        brand: _brandCtrl.text.trim(),
        category: _category,
        price: double.parse(_priceCtrl.text),
        comparePrice: _comparePriceCtrl.text.isNotEmpty
            ? double.parse(_comparePriceCtrl.text) : null,
        stock: int.parse(_stockCtrl.text),
        alertBelow: int.parse(_alertCtrl.text),
        shopId: shopId,
        createdAt: _editProduct?.createdAt ?? DateTime.now(),
      );

      if (_editProduct != null) {
        await FirebaseService.updateProduct(product);
      } else {
        await FirebaseService.addProduct(product);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editProduct != null ? 'Product updated!' : 'Product added!'),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      appBar: AppBar(
        title: Text(_editProduct != null ? 'Edit Product' : 'Add Product'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: Text('Save',
                style: TextStyle(color: AppTheme.primary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Image placeholder
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 90, height: 90,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.3),
                          style: BorderStyle.solid),
                    ),
                    child: const Center(
                      child: Text('🛒', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  ...List.generate(3, (_) => Container(
                    width: 70, height: 70,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300,
                          style: BorderStyle.solid),
                    ),
                    child: const Icon(Icons.add, color: Colors.grey),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text('Add up to 5 photos · First photo is the main product image',
                style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),

            const SizedBox(height: 16),

            _FormCard(children: [
              _FieldLabel('Product Name *'),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                    hintText: 'e.g. Basmati Rice — Premium Long Grain'),
              ),
              const SizedBox(height: 14),
              _FieldLabel('Brand Name *'),
              TextField(
                controller: _brandCtrl,
                decoration: const InputDecoration(hintText: 'e.g. India Gate'),
              ),
              const SizedBox(height: 14),
              _FieldLabel('Category *'),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(),
                items: _categories.map((cat) =>
                    DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('Price (₹) *'),
                      TextField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ],
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('Compare Price'),
                      TextField(
                        controller: _comparePriceCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ],
                  )),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('Stock Quantity *'),
                      TextField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ],
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('Alert Below *'),
                      TextField(
                        controller: _alertCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: '5'),
                      ),
                    ],
                  )),
                ],
              ),
            ]),

            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: ElevatedButton(
          onPressed: _loading ? null : _save,
          child: _loading
              ? const SizedBox(height: 20, width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(_editProduct != null ? 'Update Product' : 'Save Product'),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: TextStyle(
              color: AppTheme.textGrey,
              fontSize: 13,
              fontWeight: FontWeight.w500)),
    );
  }
}
