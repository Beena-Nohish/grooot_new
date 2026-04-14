// lib/screens/review_screen.dart
import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text('⏳', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 24),
              Text(
                'Your shop is under review',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                "We'll get back within 48 hours.\nYou'll receive a notification.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textGrey, height: 1.5),
              ),
              const SizedBox(height: 36),

              // Steps
              _Step(
                icon: '✅',
                color: AppTheme.success,
                title: 'Registration complete',
                subtitle: 'Your details have been submitted',
                done: true,
              ),
              _Step(
                icon: '🔍',
                color: AppTheme.warning,
                title: 'Agent visiting your shop',
                subtitle: 'Grooot agent will call before visiting.\nAverage time: 24 hours.',
                active: true,
              ),
              _Step(
                icon: '🏪',
                color: Colors.grey.shade300,
                title: 'Your shop goes live',
                subtitle: "You'll be notified immediately",
              ),

              const SizedBox(height: 24),

              // Info box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Text('🛡️', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Verification is free. Our agent confirms your shop and activates the Grooot Verified badge.',
                        style: TextStyle(
                            color: AppTheme.primaryDark,
                            fontSize: 13,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              OutlinedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                child: const Text('Go to Dashboard'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {},
                child: const Text('Contact Support',
                    style: TextStyle(color: AppTheme.primary)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool done;
  final bool active;

  const _Step({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.done = false,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: done
                    ? AppTheme.success
                    : active
                        ? AppTheme.warning.withOpacity(0.15)
                        : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: active
                    ? Border.all(color: AppTheme.warning, width: 2)
                    : null,
              ),
              child: Center(
                child: done
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : Text(icon, style: const TextStyle(fontSize: 20)),
              ),
            ),
            if (done || active)
              Container(
                  width: 2, height: 32,
                  color: done ? AppTheme.success : Colors.grey.shade200),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: active || done
                            ? AppTheme.textDark : Colors.grey)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: TextStyle(
                        color: AppTheme.textGrey,
                        fontSize: 13,
                        height: 1.4)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
