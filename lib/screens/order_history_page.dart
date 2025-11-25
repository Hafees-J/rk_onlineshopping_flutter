import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/order_summary.dart';
import 'order_page.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  bool loading = true;
  String? error;
  List<OrderSummary> orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => loading = true);

    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final token = auth.service.accessToken!;

      orders = await api.getOrderHistory(token: token);
    } catch (e) {
      error = "Failed to load order history";
    }

    setState(() => loading = false);
  }

  Color _statusColor(String status) {
    switch (status) {
      case "delivered":
        return Colors.green;
      case "cancelled":
        return Colors.red;
      case "out_for_delivery":
        return Colors.deepOrange;
      default:
        return Colors.amber.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Text(error!, style: const TextStyle(color: Colors.red)),
      );
    }

    if (orders.isEmpty) {
      return const Center(
        child: Text(
          "No Orders Yet",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: Colors.redAccent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final o = orders[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order ID + Shop
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order #${o.id}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(o.status.toUpperCase()),
                        backgroundColor: _statusColor(o.status).withOpacity(0.2),
                        labelStyle: TextStyle(color: _statusColor(o.status)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),
                  Text(o.shopName, style: TextStyle(color: Colors.grey[700])),

                  const SizedBox(height: 6),
                  Text(
                    "${o.createdAt.toLocal()}".split(".")[0],
                    style: TextStyle(color: Colors.grey[600]),
                  ),

                  const Divider(height: 20),

                  // Prices
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Amount:", style: TextStyle(fontSize: 16)),
                      Text(
                        "₹${o.totalPrice.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderPage(orderId: o.id),
                          ),
                        );
                      },
                      child: const Text("View Details"),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
