import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/cart_page.dart';
import '../screens/order_history_page.dart';
import '../services/auth_service.dart';

class HeaderWidget extends StatefulWidget implements PreferredSizeWidget {
  const HeaderWidget({super.key});

  @override
  State<HeaderWidget> createState() => _HeaderWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HeaderWidgetState extends State<HeaderWidget> {
  final AuthService _authService = AuthService();
  bool _isLoggedIn = false;
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadUserState();
  }

  Future<void> _loadUserState() async {
    await _authService.init();
    setState(() {
      _isLoggedIn = _authService.isLoggedIn;
      _username = _authService.username;
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _isLoggedIn = false;
      _username = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color.fromARGB(255, 189, 70, 90),
      title: Row(
        children: [
          const Text(
            "rajakumari",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
  // 🟦 Order History Button
  IconButton(
    icon: const Icon(Icons.receipt_long, color: Colors.white),
    tooltip: "Order History",
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const OrderHistoryPage()),
      );
    },
  ),

        IconButton(
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CartPage()),
            );
          },
        ),
        _isLoggedIn
            ? TextButton(
                onPressed: _logout,
                child: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.white),
                ),
              )
            : TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                  // Refresh header after login
                  await _loadUserState();
                },
                child: const Text(
                  "Sign In",
                  style: TextStyle(color: Colors.white),
                ),
              ),
      ],
    );
  }
}
