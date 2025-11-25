import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/subcategory.dart';
import '../models/shop.dart';
import '../models/shop_item.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../widgets/header_widget.dart';


class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  late ApiService api;
  List<Subcategory> subcategories = [];
  List<Shop> shops = [];
  List<ShopItem> items = [];
  List<ShopItem> filteredItems = [];

  bool loadingSubcats = true;
  bool loadingShops = false;
  bool loadingItems = false;

  int? selectedSubcat;
  int? selectedShop;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    api = ApiService();
    fetchSubcategories();
  }

  Future<void> fetchSubcategories() async {
    setState(() => loadingSubcats = true);
    try {
      subcategories = await api.fetchSubcategories();
    } catch (_) {
      showSnack("Failed to load subcategories");
    } finally {
      setState(() => loadingSubcats = false);
    }
  }

  Future<void> fetchShops(int subId) async {
    setState(() {
      selectedSubcat = subId;
      loadingShops = true;
      shops = [];
      selectedShop = null;
      items = [];
    });
    try {
      shops = await api.fetchShopsBySubcategory(subId);
    } catch (_) {
      showSnack("Failed to load shops");
    } finally {
      setState(() => loadingShops = false);
    }
  }

  Future<void> fetchItems(int shopId) async {
    setState(() {
      selectedShop = shopId;
      loadingItems = true;
      items = [];
      filteredItems = [];
      searchQuery = "";
    });
    try {
      items = await api.fetchShopItems(shopId);
      filteredItems = items;
    } catch (_) {
      showSnack("Failed to load items");
    } finally {
      setState(() => loadingItems = false);
    }
  }

  void handleSearch(String query) {
    setState(() {
      searchQuery = query;
      filteredItems = items
          .where((i) => i.itemName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      appBar: const HeaderWidget(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banner
              Stack(
                children: [
                  Image.network(
                    "https://images.pexels.com/photos/958545/pexels-photo-958545.jpeg",
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    height: 250,
                    color: Colors.black.withOpacity(0.45),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text("Arabian Cafe",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 28)),
                        Text("Delicious meals delivered to your doorstep",
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  )
                ],
              ),

              // Subcategories
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("What's on your mind?",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    if (loadingSubcats)
                      const Center(child: CircularProgressIndicator())
                    else if (subcategories.isEmpty)
                      const Text("No categories available")
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 0.8),
                        itemCount: subcategories.length,
                        itemBuilder: (_, i) {
                          final sub = subcategories[i];
                          return GestureDetector(
                            onTap: () => fetchShops(sub.id),
                            child: Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 2,
                              child: Column(
                                children: [
                                  Expanded(
                                      child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12)),
                                    child: Image.network(sub.image,
                                        width: double.infinity,
                                        fit: BoxFit.cover),
                                  )),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(sub.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),

              if (selectedSubcat != null) _buildShopSection(),
              if (selectedShop != null)
                _buildItemsSection(authProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopSection() {
    if (loadingShops) return const CircularProgressIndicator();
    if (shops.isEmpty) return const Text("No shops found.");

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Choose your nearest restaurant",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: shops.length,
            itemBuilder: (_, i) {
              final shop = shops[i];
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(shop.image,
                          width: double.infinity, fit: BoxFit.cover),
                    )),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(shop.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                        onPressed: () => fetchItems(shop.id),
                        child: const Text("View Menu"))
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildItemsSection(AuthProvider authProvider) {
    if (loadingItems) return const CircularProgressIndicator();
    if (items.isEmpty) return const Text("No items available.");

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: "Search menu items"),
            onChanged: handleSearch,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemCount: filteredItems.length,
            itemBuilder: (_, i) {
              final item = filteredItems[i];
              return Card(
                child: Column(
                  children: [
                    Expanded(
                      child: Image.network(item.displayImage,
                          width: double.infinity, fit: BoxFit.cover),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.itemName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text("₹${item.totalAmount}",
                              style: const TextStyle(color: Colors.red)),
                          ElevatedButton(
                              onPressed: () async {
                                if (!authProvider.isLoggedIn) {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const LoginScreen()));
                                  return;
                                }
                                try {
                                  await api.addToCart(
                                    item.id,
                                    token: authProvider.service.accessToken!,
                                  );
                                  showSnack("${item.itemName} added to cart!");
                                } catch (_) {
                                  showSnack("Failed to add item to cart");
                                }
                              },
                              child: const Text("Add to Cart"))
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
