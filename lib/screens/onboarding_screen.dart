// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../models/shop_model.dart';
import '../services/firebase_service.dart';
import '../services/app_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  final PageController _pageCtrl = PageController();

  // Form data
  String _shopName = '';
  String _ownerName = '';
  String _selectedCategory = 'Grocery & Kirana';
  String _address = '';
  bool _loading = false;

  final _nameCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final List<Map<String, String>> _categories = [
    {'label': 'Grocery & Kirana', 'emoji': '🛒'},
    {'label': 'Fashion & Clothing', 'emoji': '👗'},
    {'label': 'Electronics Accessories', 'emoji': '📱'},
    {'label': 'Home & Lifestyle', 'emoji': '🏠'},
  ];

  void _nextStep() {
    if (_step < 2) {
      setState(() => _step++);
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _registerShop() async {
    setState(() => _loading = true);
    try {
      final phone = FirebaseService.currentUser?.phoneNumber ?? '';
      final shop = Shop(
        id: '',
        name: _nameCtrl.text.trim(),
        ownerName: _ownerCtrl.text.trim(),
        phone: phone,
        address: _addressCtrl.text.trim(),
        category: _selectedCategory,
        createdAt: DateTime.now(),
      );
      final shopId = await FirebaseService.createShop(shop);
      if (!mounted) return;
      await context.read<AppProvider>().setShopId(shopId);
      Navigator.pushReplacementNamed(context, '/review');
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
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Progress bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_step + 1) / 3,
                    backgroundColor: Colors.grey.shade200,
                    color: AppTheme.primary,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Step ${_step + 1} of 3',
                        style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: PageView(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(),
                _buildStep2(),
                _buildStep3(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What\'s your shop name?',
              style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('This will be visible to your customers',
              style: TextStyle(color: AppTheme.textGrey)),
          const SizedBox(height: 28),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Shop Name *',
              hintText: "e.g. Ram's Kirana Store",
            ),
            onChanged: (v) => setState(() => _shopName = v),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ownerCtrl,
            decoration: const InputDecoration(
              labelText: 'Owner Name *',
              hintText: 'Your full name',
            ),
            onChanged: (v) => setState(() => _ownerName = v),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _shopName.isNotEmpty && _ownerName.isNotEmpty ? _nextStep : null,
            child: const Text('Next →'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What do you sell?',
              style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categories.map((cat) {
              final selected = _selectedCategory == cat['label'];
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat['label']!),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 60) / 2,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryLight : Colors.white,
                    border: Border.all(
                        color: selected ? AppTheme.primary : Colors.grey.shade200,
                        width: selected ? 2 : 1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(cat['emoji']!, style: const TextStyle(fontSize: 36)),
                      const SizedBox(height: 8),
                      Text(cat['label']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected ? AppTheme.primary : AppTheme.textDark)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Shop Address', style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              hintText: 'Search your shop address...',
            ),
            onChanged: (v) => setState(() => _address = v),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _address.isNotEmpty ? _nextStep : null,
            child: const Text('Next →'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Almost done!',
              style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Review your shop details',
              style: TextStyle(color: AppTheme.textGrey)),
          const SizedBox(height: 28),
          _DetailRow('Shop Name', _nameCtrl.text),
          _DetailRow('Owner', _ownerCtrl.text),
          _DetailRow('Category', _selectedCategory),
          _DetailRow('Address', _addressCtrl.text),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('✅', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'A Grooot agent will visit to verify your shop within 24 hours.',
                    style: TextStyle(color: AppTheme.primaryDark, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _loading ? null : _registerShop,
            child: _loading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Register Shop'),
          ),
        ],
      ),
    );
  }

  Widget _DetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100,
            child: Text(label,
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13))),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
