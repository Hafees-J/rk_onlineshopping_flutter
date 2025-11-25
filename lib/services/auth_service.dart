import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "http://localhost:8000/api/users/";

  String? accessToken;
  String? refreshToken;
  String? role;
  String? username;
  String? shopId;
  String? mobileNumber;

  // 🔹 Initialize by reading tokens from local storage
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString('access_token');
    refreshToken = prefs.getString('refresh_token');
    role = prefs.getString('role');
    username = prefs.getString('username');
    shopId = prefs.getString('shop_id');
    mobileNumber = prefs.getString('mobile_number');
  }

  // 🔹 Login
  Future<void> login(String username, String password) async {
    final url = Uri.parse("${baseUrl}login/");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      accessToken = data['access'];
      refreshToken = data['refresh'];
      role = data['role'];
      this.username = data['username'];
      mobileNumber = data['mobile_number'];

      // If shop admin → fetch shop info
      if (role == "shopadmin") {
        await _fetchShopId();
      }

      // Save tokens and user info locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', accessToken!);
      await prefs.setString('refresh_token', refreshToken!);
      await prefs.setString('role', role!);
      await prefs.setString('username', this.username!);
      await prefs.setString('mobile_number', mobileNumber ?? "");
      if (shopId != null) await prefs.setString('shop_id', shopId!);
    } else {
      throw Exception("Login failed: ${res.statusCode} → ${res.body}");
    }
  }

  // 🔹 Register
  Future<void> register(String username, String mobile, String password) async {
    final url = Uri.parse("${baseUrl}register/");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "mobile_number": mobile,
        "password": password,
      }),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      // Auto-login after registration
      await login(username, password);
    } else {
      throw Exception("Registration failed: ${res.statusCode} → ${res.body}");
    }
  }

  // 🔹 Fetch shop info if user is shop admin
  Future<void> _fetchShopId() async {
    final url = Uri.parse("${baseUrl}../shops/my-shop/");
    final res = await http.get(url, headers: {"Authorization": "Bearer $accessToken"});
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      shopId = data['shop_id'].toString();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('shop_id', shopId!);
    }
  }

  // 🔹 Refresh access token
  Future<void> refreshAccessToken() async {
    if (refreshToken == null) return;
    final url = Uri.parse("${baseUrl}refresh/");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"refresh": refreshToken}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      accessToken = data['access'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', accessToken!);
    } else {
      await logout();
    }
  }

  // 🔹 Logout and clear saved tokens
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    accessToken = null;
    refreshToken = null;
    role = null;
    username = null;
    shopId = null;
    mobileNumber = null;
  }

  // 🔹 Header helper for authenticated requests
  Map<String, String> getAuthHeaders() {
    return {
      "Authorization": "Bearer $accessToken",
      "Content-Type": "application/json",
    };
  }

  bool get isLoggedIn => accessToken != null;
}
