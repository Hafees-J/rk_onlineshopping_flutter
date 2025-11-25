import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/cart_item.dart';
import '../services/auth_service.dart';
import '../screens/checkout_page.dart';


class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService(); // ✅ new

  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeAndFetch();
  }

  Future<void> _initializeAndFetch() async {
    await _authService.init(); // ✅ load tokens
    _fetchCart();
  }

  Future<void> _fetchCart() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = _authService.accessToken ?? '';
      final items = await _apiService.fetchCart(token: token);
      setState(() => _cartItems = items);
    } catch (e) {
      setState(() => _errorMessage = "Failed to load cart: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateQuantity(CartItem item, int newQuantity) async {
    if (newQuantity < 1) return;
    setState(() => _isLoading = true);

    try {
      final token = _authService.accessToken ?? '';
      await _apiService.updateCartItem(item.id, newQuantity, token: token);
      await _fetchCart();
    } catch (e) {
      _showSnackBar("Error updating item: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteItem(CartItem item) async {
    setState(() => _isLoading = true);

    try {
      final token = _authService.accessToken ?? '';
      await _apiService.deleteCartItem(item.id, token: token);
      _showSnackBar("Item removed");
      await _fetchCart();
    } catch (e) {
      _showSnackBar("Error removing item: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  double get totalAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart",style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
        backgroundColor: const Color.fromARGB(255, 189, 70, 90),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _cartItems.isEmpty
                  ? const Center(child: Text("Your cart is empty"))
                  : RefreshIndicator(
                      onRefresh: _fetchCart,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _cartItems.length,
                        itemBuilder: (context, index) {
                          final item = _cartItems[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: item.displayImage != null
                                  ? Image.network(
                                      item.displayImage!,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.fastfood, size: 40),
                              title: Text(item.shopItemName),
                              subtitle: Text(
                                "₹${item.price.toStringAsFixed(2)} × ${item.quantity} = ₹${(item.price * item.quantity).toStringAsFixed(2)}",
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () =>
                                        _updateQuantity(item, item.quantity - 1),
                                  ),
                                  Text(
                                    item.quantity.toString(),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () =>
                                        _updateQuantity(item, item.quantity + 1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                                    onPressed: () => _deleteItem(item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
      bottomNavigationBar: _cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, -2))
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total: ₹${totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CheckoutPage()),
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color.fromARGB(255, 189, 70, 90),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  ),
  child: const Text(
    "Checkout",
    style: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
  ),
)

                ],
              ),
            )
          : null,
    );
  }
}
