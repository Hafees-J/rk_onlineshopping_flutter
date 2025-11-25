import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/subcategory.dart';
import '../models/shop.dart';
import '../models/shop_item.dart';
import '../models/cart_item.dart';
import '../models/address.dart';
import '../models/order_detail.dart';
import '../models/order_summary.dart';


class ApiService {
  static const String baseUrl = "http://localhost:8000/api";

  // ---------- COMMON HELPERS WITH OPTIONAL TOKEN ----------

  Future<dynamic> _get(String endpoint, {String? token}) async {
    final url = Uri.parse("$baseUrl$endpoint");
    print("➡️ GET: $url");

    final headers = {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    try {
      final response = await http.get(url, headers: headers);
      print("⬅️ Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw Exception("GET $endpoint failed: ${response.statusCode} ${response.reasonPhrase}");
      }
    } catch (e) {
      print("❌ Error in GET $endpoint: $e");
      rethrow;
    }
  }

  Future<dynamic> _post(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final url = Uri.parse("$baseUrl$endpoint");
    print("➡️ POST: $url\nPayload: $data");

    final headers = {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    try {
      final response = await http.post(url, headers: headers, body: jsonEncode(data));
      print("⬅️ Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body.isNotEmpty ? response.body : '{}');
      } else {
        throw Exception("POST $endpoint failed: ${response.statusCode} ${response.reasonPhrase}");
      }
    } catch (e) {
      print("❌ Error in POST $endpoint: $e");
      rethrow;
    }
  }

  Future<dynamic> _patch(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final url = Uri.parse("$baseUrl$endpoint");
    print("➡️ PATCH: $url\nPayload: $data");

    final headers = {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    try {
      final response = await http.patch(url, headers: headers, body: jsonEncode(data));
      print("⬅️ Response [${response.statusCode}]: ${response.body}");

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body.isNotEmpty ? response.body : '{}');
      } else {
        throw Exception("PATCH $endpoint failed: ${response.statusCode} ${response.reasonPhrase}");
      }
    } catch (e) {
      print("❌ Error in PATCH $endpoint: $e");
      rethrow;
    }
  }

  Future<void> _delete(String endpoint, {String? token}) async {
    final url = Uri.parse("$baseUrl$endpoint");
    print("➡️ DELETE: $url");

    final headers = {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };

    try {
      final response = await http.delete(url, headers: headers);
      print("⬅️ Response [${response.statusCode}]");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception("DELETE $endpoint failed: ${response.statusCode} ${response.reasonPhrase}");
      }
    } catch (e) {
      print("❌ Error in DELETE $endpoint: $e");
      rethrow;
    }
  }

  // ---------- PRODUCT APIs (Public) ----------

  Future<List<Subcategory>> fetchSubcategories() async {
    final data = await _get("/products/subcategories/available/");
    final List<Subcategory> subcategories =
        (data as List).map((e) => Subcategory.fromJson(e)).toList();

    // ✅ Keep only unique subcategories by name
    final uniqueMap = <String, Subcategory>{};
    for (var sub in subcategories) {
      uniqueMap[sub.name] = sub;
    }

    return uniqueMap.values.toList();
  }


  Future<List<Shop>> fetchShopsBySubcategory(int id) async {
    final data = await _get("/products/shops/by-subcategory/$id/");
    return (data as List).map((e) => Shop.fromJson(e)).toList();
  }

  Future<List<ShopItem>> fetchShopItems(int shopId) async {
    final data = await _get("/products/shops/$shopId/items/");
    return (data as List).map((e) => ShopItem.fromJson(e)).toList();
  }

  // ---------- 🛒 CART APIs (Require Auth) ----------

  Future<void> addToCart(int itemId, {required String token}) async {
    await _post("/orders/cart/", {"shop_item": itemId, "quantity": 1}, token: token);
  }

  Future<List<CartItem>> fetchCart({required String token}) async {
    final data = await _get("/orders/cart/", token: token);
    return (data as List).map((e) => CartItem.fromJson(e)).toList();
  }

  Future<void> updateCartItem(int itemId, int quantity, {required String token}) async {
    await _patch("/orders/cart/$itemId/", {"quantity": quantity}, token: token);
  }

  Future<void> deleteCartItem(int itemId, {required String token}) async {
    await _delete("/orders/cart/$itemId/", token: token);
  }

    // Calculate delivery info (POST /orders/calculate-delivery-distance/)
  Future<Map<String, dynamic>> calculateDelivery({
    required double userLat,
    required double userLng,
    required double shopLat,
    required double shopLng,
    required int shopId,
    required double totalOrderAmount,
    required String token,
  }) async {
    final payload = {
      "user_lat": userLat,
      "user_lng": userLng,
      "shop_lat": shopLat,
      "shop_lng": shopLng,
      "shop_id": shopId,
      "total_order_amount": totalOrderAmount,
    };

    final res = await _post("/orders/calculate-delivery-distance/", payload, token: token);
    // _post returns decoded JSON (Map or List)
    return res as Map<String, dynamic>;
  }

  // Checkout (POST /orders/cart/checkout/)
  // Returns the decoded response (expected to contain order_id)
  Future<Map<String, dynamic>> checkoutCart({
    required int deliveryAddressId,
    required double deliveryCharge,
    required String token,
  }) async {
    final payload = {
      "delivery_address": deliveryAddressId,
      "delivery_charge": deliveryCharge,
    };

    final res = await _post("/orders/cart/checkout/", payload, token: token);
    return res as Map<String, dynamic>;
  }

// ---------------- USER ADDRESS APIs ----------------
Future<List<Address>> getUserAddresses({required String token}) async {
  final data = await _get("/users/addresses/", token: token);

  // Ensure it's a list
  if (data is! List) {
    throw Exception(
      "Invalid address response: expected List but got ${data.runtimeType}",
    );
  }

  // Safely map each item
  return data
      .map<Address>(
        (item) => Address.fromJson(item as Map<String, dynamic>),
      )
      .toList();
}

// inside ApiService class

  // ---------- ORDER DETAILS ----------
  Future<OrderDetail> fetchOrderDetails(int orderId, {required String token}) async {
    final data = await _get("/orders/orders/$orderId/details/", token: token);
    if (data is Map<String, dynamic>) {
      return OrderDetail.fromJson(data);
    } else {
      // defensive: sometimes jsonDecode gives JSMap; convert if needed
      return OrderDetail.fromJson(Map<String, dynamic>.from(data));
    }
  }
Future<List<OrderSummary>> getOrderHistory({required String token}) async {
  final data = await _get("/orders/orders/", token: token);

  if (data is! List) throw Exception("Invalid order history response");

  return data.map((o) => OrderSummary.fromJson(o)).toList();
}

Future<void> postAddress(Map<String, dynamic> payload, {required String token}) async {
  final res = await _post("/users/addresses/", payload, token: token);

  // If it does not throw error, it is saved.
  return;
}

}
