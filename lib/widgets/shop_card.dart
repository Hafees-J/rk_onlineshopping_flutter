import 'package:flutter/material.dart';
import '../models/shop.dart';

class ShopCard extends StatelessWidget {
  final Shop shop;
  final VoidCallback onViewMenu;

  const ShopCard({super.key, required this.shop, required this.onViewMenu});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(shop.image,
                  width: double.infinity, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(shop.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          TextButton(
            onPressed: onViewMenu,
            child: const Text("View Menu"),
          ),
        ],
      ),
    );
  }
}
