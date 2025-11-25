import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/customer_dashboard_screen.dart';
import 'screens/login_screen.dart';
import '../services/api_service.dart';


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        Provider(create: (_) => ApiService()),   // REQUIRED
      ],
      child: const MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Wait until auth initialization finishes
    if (!authProvider.isInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'Food Ordering',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xfff8f9fa),
      ),
      // 🔹 If logged in → go to dashboard, else → login screen
      home: authProvider.isLoggedIn
          ? const CustomerDashboardScreen()
         : const CustomerDashboardScreen(),
         // : const LoginScreen(),
    );
  }
}
