import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/user_provider.dart';
import 'providers/laundry_provider.dart';
import 'providers/vendor_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/vendor/vendor_main_navigation.dart';
import 'services/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Database Helper and check active user session
  final dbHelper = DatabaseHelper.instance;
  final activeUser = await dbHelper.getActiveUser();
  final bool isLoggedIn = activeUser != null;
  final String role = activeUser != null ? (activeUser['role'] as String? ?? 'customer') : 'customer';

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LaundryProvider()),
        ChangeNotifierProvider(create: (_) => VendorProvider()),
      ],
      child: CleanCloudApp(isLoggedIn: isLoggedIn, role: role),
    ),
  );
}

class CleanCloudApp extends StatelessWidget {
  final bool isLoggedIn;
  final String role;
  const CleanCloudApp({super.key, required this.isLoggedIn, required this.role});

  @override
  Widget build(BuildContext context) {
    Widget homeWidget;
    if (isLoggedIn) {
      if (role == 'vendor') {
        homeWidget = const VendorMainNavigation();
      } else {
        homeWidget = const MainNavigation();
      }
    } else {
      homeWidget = const OnboardingScreen();
    }

    return MaterialApp(
      title: 'CleanCloud Laundry',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: homeWidget,
    );
  }
}
