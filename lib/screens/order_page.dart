// screens/order_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/order_detail.dart';
import '../models/order_item.dart';

class OrderPage extends StatefulWidget {
  final int orderId;

  const OrderPage({Key? key, required this.orderId}) : super(key: key);

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late int orderId;
  bool loading = true;
  String? error;
  OrderDetail? order;

  @override
  void initState() {
    super.initState();
    orderId = widget.orderId; // use the passed orderId
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final api = Provider.of<ApiService>(context, listen: false);
      final token = auth.service.accessToken;
      if (token == null) throw Exception("Not authenticated");

      final fetched = await api.fetchOrderDetails(orderId, token: token);
      setState(() => order = fetched);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    // simple friendly format
    return "${dt.day.toString().padLeft(2,'0')}-${dt.month.toString().padLeft(2,'0')}-${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Order Details")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Order Details")),
        body: Center(child: Text("Error: $error")),
      );
    }

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Order Details")),
        body: const Center(child: Text("No order data.")),
      );
    }

    final taxableTotal = order!.taxableTotal;
    final gst = order!.gst;
    final deliveryCharge = order!.deliveryCharge;
    final totalPrice = order!.totalPrice;

    return Scaffold(
      appBar: AppBar(title: const Text("Invoice")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: Text("🧾 Invoice", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        "Order #${order!.id}  |  ${_formatDate(order!.createdAt)}",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Customer & Shop
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text("Customer Details", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(order!.customerName),
                          Text(order!.customerEmail),
                          Text(order!.customerMobile),
                        ]),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          const Text("Shop", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(order!.shopName),
                        ]),
                      ],
                    ),

                    const Divider(height: 28),

                    // Delivery Address
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text("Delivery Address", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (order!.deliveryAddressDetails != null)
                        Text(
                          "${order!.deliveryAddressDetails!['address_line'] ?? ''}, ${order!.deliveryAddressDetails!['city'] ?? ''}, ${order!.deliveryAddressDetails!['state'] ?? ''} - ${order!.deliveryAddressDetails!['postal_code'] ?? ''}",
                        )
                      else
                        const Text("N/A", style: TextStyle(color: Colors.black54)),
                    ]),

                    const SizedBox(height: 16),

                    // Items table (using DataTable)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text("#")),
                          DataColumn(label: Text("Item")),
                          DataColumn(label: Text("Qty"), numeric: true),
                          DataColumn(label: Text("Taxable (₹)"), numeric: true),
                          DataColumn(label: Text("GST (₹)"), numeric: true),
                          DataColumn(label: Text("Total (₹)"), numeric: true),
                        ],
                        rows: order!.items.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final it = entry.value;
                          return DataRow(cells: [
                            DataCell(Text("${idx + 1}")),
                            DataCell(Text(it.shopItemName)),
                            DataCell(Text("${it.quantity}")),
                            DataCell(Text(it.taxableAmount.toStringAsFixed(2))),
                            DataCell(Text(it.gst.toStringAsFixed(2))),
                            DataCell(Text((it.price * it.quantity).toStringAsFixed(2))),
                          ]);
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Summary
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: 350,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Divider(),
                            _summaryRow("Taxable Total:", "₹${taxableTotal.toStringAsFixed(2)}"),
                            const SizedBox(height: 6),
                            _summaryRow("GST:", "₹${gst.toStringAsFixed(2)}"),
                            const SizedBox(height: 6),
                            _summaryRow("Delivery Charge:", "₹${deliveryCharge.toStringAsFixed(2)}"),
                            const Divider(),
                            _summaryRowBold("Total Payable:", "₹${totalPrice.toStringAsFixed(2)}"),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Status & payment
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text("Status: ${order!.status}"),
                      Text("Payment: ${order!.paymentStatus}"),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String left, String right) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(left),
      Text(right),
    ]);
  }

  Widget _summaryRowBold(String left, String right) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(left, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(right, style: const TextStyle(fontWeight: FontWeight.bold)),
    ]);
  }
}
