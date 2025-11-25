import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/cart_item.dart';
import '../models/address.dart';
import '../screens/order_page.dart';
import '../screens/add_address_page.dart';

class CheckoutPage extends StatefulWidget {
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool isLoading = true;
  bool isCalculating = false;
  bool isPlacingOrder = false;

  List<CartItem> cartItems = [];
  List<Address> savedAddresses = [];

  int? selectedAddressId;
  double cartTotal = 0.0;
  double deliveryCharge = 0.0;
  double grandTotal = 0.0;

  double? userLat;
  double? userLng;
  double? shopLat;
  double? shopLng;
  int? shopId;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  // ---------------------- LOAD PAGE -------------------------
  Future<void> _loadPage() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final api = Provider.of<ApiService>(context, listen: false);
      final token = auth.service.accessToken!;

      // 1. Fetch cart
      cartItems = await api.fetchCart(token: token);

      // 2. Fetch saved addresses (already parsed)
      savedAddresses = await api.getUserAddresses(token: token);

      if (savedAddresses.isNotEmpty) {
        final first = savedAddresses.first;

        selectedAddressId = first.id;
        userLat = first.latitude;
        userLng = first.longitude;
      }

      // 3. Compute cart total
      cartTotal = cartItems.fold(
        0.0,
        (sum, item) => sum + (item.price * item.quantity),
      );

        // Extract shop details from first cart item
        if (cartItems.isNotEmpty) {
          final first = cartItems.first;
          shopId = first.shopId;
          shopLat = first.shopLat;
          shopLng = first.shopLng;
        }


      if (userLat != null && shopLat != null) {
        await _calculateDeliveryCharge();
      } else {
        grandTotal = cartTotal;
      }
    } catch (e) {
      print("Checkout load error: $e");
    }

    setState(() => isLoading = false);
  }

  // ---------------------- DELIVERY CHARGE -------------------------
  Future<void> _calculateDeliveryCharge() async {
    if (userLat == null || shopLat == null) return;

    setState(() => isCalculating = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final api = Provider.of<ApiService>(context, listen: false);
      final token = auth.service.accessToken!;

      final data = await api.calculateDelivery(
        userLat: userLat!,
        userLng: userLng!,
        shopLat: shopLat!,
        shopLng: shopLng!,
        shopId: shopId!,
        totalOrderAmount: cartTotal,
        token: token,
      );

      deliveryCharge =
          double.tryParse(data["delivery_charge"].toString()) ?? 0.0;
      grandTotal = cartTotal + deliveryCharge;
    } catch (e) {
      print("Delivery calculation error: $e");
    }

    setState(() => isCalculating = false);
  }

  // ---------------------- PLACE ORDER -------------------------
Future<void> _placeOrder() async {
  if (selectedAddressId == null) return;

  setState(() => isPlacingOrder = true);

  try {
    final api = Provider.of<ApiService>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final token = auth.service.accessToken!;

    final res = await api.checkoutCart(
      deliveryAddressId: selectedAddressId!,
      deliveryCharge: deliveryCharge,
      token: token,
    );

    int orderId = res["order_id"];

    // Navigate directly to OrderPage without main.dart routes
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderPage(orderId: orderId),
      ),
    );
  } catch (e) {
    print("Order place error: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order failed. Please try again")),
    );
  }

  setState(() => isPlacingOrder = false);
}

  // ---------------------- UI -------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text("Checkout")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Checkout")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---------------- ADDRESS SECTION ----------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Select Delivery Address",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
TextButton(
  onPressed: () async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddAddressPage()),
    );

    if (added == true) {
      _loadPage(); // refresh addresses + recalc delivery
    }
  },
  child: Text("Add New"),
)

              ],
            ),

            if (savedAddresses.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text("⚠ No saved addresses. Please add one."),
              ),

            if (savedAddresses.isNotEmpty)
              DropdownButton<int>(
                value: selectedAddressId,
                isExpanded: true,
                items: savedAddresses.map((Address a) {
                  return DropdownMenuItem(
                    value: a.id,
                    child: Text("${a.addressLine}, ${a.city}"),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val == null) return;

                  final selected =
                      savedAddresses.firstWhere((x) => x.id == val);

                  setState(() {
                    selectedAddressId = val;
                    userLat = selected.latitude;
                    userLng = selected.longitude;
                  });

                  if (shopLat != null) _calculateDeliveryCharge();
                },
              ),

            SizedBox(height: 20),

            // ---------------- CART ITEMS ----------------
            Expanded(
              child: ListView(
                children: cartItems.map((item) {
                  return ListTile(
                    title: Text(item.shopItemName),
                    subtitle: Text("Qty: ${item.quantity}"),
                    trailing: Text(
                      "₹ ${(item.price * item.quantity).toStringAsFixed(2)}",
                    ),
                  );
                }).toList(),
              ),
            ),

            Divider(),

            // ---------------- PRICE DETAILS ----------------
            _priceRow("Cart Total", cartTotal),
            _priceRow(
              "Delivery Charge",
              isCalculating ? null : deliveryCharge,
              isLoading: isCalculating,
            ),
            _priceRow("Grand Total", grandTotal, isBold: true),

            SizedBox(height: 20),

            // ---------------- PLACE ORDER BUTTON ----------------
            ElevatedButton(
              onPressed: isPlacingOrder ? null : _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: Size(double.infinity, 50),
              ),
              child: isPlacingOrder
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Place Order",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------- PRICE ROW WIDGET -------------------------
  Widget _priceRow(String title, double? amount,
      {bool isBold = false, bool isLoading = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
          isLoading
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  amount == null ? "--" : "₹ ${amount.toStringAsFixed(2)}",
                  style: TextStyle(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                ),
        ],
      ),
    );
  }
}
