import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/app_provider.dart';
import 'utils/theme.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell.dart';
import 'screens/add_product_screen.dart';
import 'screens/review_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/plan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const GroootApp(),
    ),
  );
}

class GroootApp extends StatelessWidget {
  const GroootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grooot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/':            (_) => const SplashScreen(),
        '/welcome':     (_) => const WelcomeScreen(),
        '/auth':        (_) => const AuthScreen(),
        '/onboarding':  (_) => const OnboardingScreen(),
        '/review':      (_) => const ReviewScreen(),
        '/plan':        (_) => const PlanScreen(),
        '/home':        (_) => const MainShell(),
        '/add-product': (_) => const AddProductScreen(),
        '/order-detail':(_) => const OrderDetailScreen(),
      },
    );
  }
}
