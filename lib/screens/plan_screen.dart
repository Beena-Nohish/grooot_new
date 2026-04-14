// lib/screens/plan_screen.dart
import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  String _selected = 'growth';

  final List<Map<String, dynamic>> _plans = [
    {
      'id': 'starter',
      'name': 'Starter',
      'price': 299,
      'features': [
        'Online storefront + product listing',
        'Order management with alarm',
        'Basic analytics (5 metrics)',
        'WhatsApp order notifications',
        'Offline billing (manual entry)',
      ],
      'popular': false,
      'color': Colors.white,
      'textColor': AppTheme.textDark,
    },
    {
      'id': 'growth',
      'name': 'Growth',
      'price': 599,
      'features': [
        'Everything in Starter',
        'Full analytics dashboard',
        'In-app counter billing',
        'Staff account access',
        '200 broadcasts/month',
      ],
      'popular': true,
      'color': AppTheme.primary,
      'textColor': Colors.white,
    },
    {
      'id': 'pro',
      'name': 'Pro',
      'price': 999,
      'features': [
        'Everything in Growth',
        'Live shopping feature',
        'Auto-marketing tools',
        'Quick Zone delivery',
        'Unlimited broadcasts',
        'Priority support',
      ],
      'popular': false,
      'color': AppTheme.accent,
      'textColor': Colors.white,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgGrey,
      appBar: AppBar(
        title: const Text('Choose your plan'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('Start with any plan. Upgrade anytime.',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: _plans.map((plan) {
          final isSelected = _selected == plan['id'];
          final isPopular = plan['popular'] as bool;

          return GestureDetector(
            onTap: () => setState(() => _selected = plan['id']),
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(
                        color: AppTheme.primary.withOpacity(0.15),
                        blurRadius: 12, offset: const Offset(0, 4))]
                    : [],
              ),
              child: Column(
                children: [
                  if (isPopular)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('⭐', style: TextStyle(fontSize: 14)),
                          SizedBox(width: 6),
                          Text('MOST POPULAR',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 1)),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(plan['name'],
                            style: GoogleFonts.inter(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('₹${plan['price']}',
                                style: GoogleFonts.inter(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.primary)),
                            Text('/month',
                                style: TextStyle(
                                    color: AppTheme.textGrey, fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ...(plan['features'] as List<String>).map((f) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  const Text('✓ ',
                                      style: TextStyle(
                                          color: AppTheme.primary,
                                          fontWeight: FontWeight.w700)),
                                  Expanded(
                                      child: Text(f,
                                          style: TextStyle(
                                              color: AppTheme.textGrey,
                                              fontSize: 14))),
                                ],
                              ),
                            )),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: isPopular
                              ? ElevatedButton(
                                  onPressed: () {},
                                  child: const Text('Select'),
                                )
                              : OutlinedButton(
                                  onPressed: () {},
                                  child: const Text('Select'),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: ElevatedButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
          child: const Text('Proceed to Pay'),
        ),
      ),
    );
  }
}
