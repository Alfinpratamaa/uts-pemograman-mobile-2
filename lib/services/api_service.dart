import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'http://167.71.124.150:5000/api';
  
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders({bool auth = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ============ AUTH ============
  static Future<Map<String, dynamic>> register(String email, String password, String fullName) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
        'full_name': fullName,
      }),
    );
    
    final data = json.decode(response.body);
    if (response.statusCode == 201) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      await prefs.setString('user', json.encode(data['user']));
      return data;
    } else {
      throw Exception(data['error'] ?? 'Registration failed');
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );
    
    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      await prefs.setString('user', json.encode(data['user']));
      return data;
    } else {
      throw Exception(data['error'] ?? 'Login failed');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr != null) {
      return json.decode(userStr);
    }
    return null;
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // ============ PASSWORD RESET ============
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email}),
    );
    
    return json.decode(response.body);
  }

  static Future<Map<String, dynamic>> resetPassword(String token, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'token': token,
        'password': password,
      }),
    );
    
    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['error'] ?? 'Reset failed');
    }
  }

  static Future<void> resendVerification() async {
    final headers = await getHeaders(auth: true);
    await http.post(
      Uri.parse('$baseUrl/auth/resend-verification'),
      headers: headers,
    );
  }

  // ============ PRODUCTS ============
  static Future<List<Product>> fetchProducts({int? categoryId, String? search}) async {
    String url = '$baseUrl/products';
    List<String> params = [];
    
    if (categoryId != null) params.add('category_id=$categoryId');
    if (search != null && search.isNotEmpty) params.add('search=$search');
    
    if (params.isNotEmpty) {
      url += '?${params.join('&')}';
    }
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((item) => Product.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  static Future<Product> fetchProduct(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/products/$id'));
    
    if (response.statusCode == 200) {
      return Product.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load product');
    }
  }

  // ============ CATEGORIES ============
  static Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories'));
    
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // ============ WISHLIST ============
  static Future<List<Product>> fetchWishlist() async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/wishlist'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((item) => Product.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load wishlist');
    }
  }

  static Future<void> addToWishlist(int productId) async {
    final headers = await getHeaders(auth: true);
    final response = await http.post(
      Uri.parse('$baseUrl/wishlist/$productId'),
      headers: headers,
    );
    
    if (response.statusCode != 201) {
      throw Exception('Failed to add to wishlist');
    }
  }

  static Future<void> removeFromWishlist(int productId) async {
    final headers = await getHeaders(auth: true);
    await http.delete(
      Uri.parse('$baseUrl/wishlist/$productId'),
      headers: headers,
    );
  }

  static Future<bool> isInWishlist(int productId) async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/wishlist/check/$productId'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['inWishlist'] ?? false;
    }
    return false;
  }

  // ============ ORDERS ============
  static Future<List<Map<String, dynamic>>> fetchOrders() async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load orders');
    }
  }

  static Future<Map<String, dynamic>> fetchOrder(int id) async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/orders/$id'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load order');
    }
  }

  static Future<Map<String, dynamic>> createOrder(List<Map<String, dynamic>> items, String shippingAddress) async {
    final headers = await getHeaders(auth: true);
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
      body: json.encode({
        'items': items,
        'shipping_address': shippingAddress,
      }),
    );
    
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create order');
    }
  }

  static Future<Map<String, dynamic>> getPaymentStatus(int orderId) async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/orders/$orderId/payment-status'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get payment status');
    }
  }

  // ============ ADMIN - PRODUCTS ============
  static Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data) async {
    final headers = await getHeaders(auth: true);
    final response = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: headers,
      body: json.encode(data),
    );
    
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create product');
    }
  }

  static Future<Map<String, dynamic>> updateProduct(int id, Map<String, dynamic> data) async {
    final headers = await getHeaders(auth: true);
    final response = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
      body: json.encode(data),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update product');
    }
  }

  static Future<void> deleteProduct(int id) async {
    final headers = await getHeaders(auth: true);
    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to delete product: ${response.statusCode} - ${response.body}');
    }
  }

  // ============ ADMIN - CATEGORIES ============
  static Future<Map<String, dynamic>> createCategory(String name) async {
    final headers = await getHeaders(auth: true);
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: headers,
      body: json.encode({'name': name}),
    );
    
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create category');
    }
  }

  static Future<void> deleteCategory(int id) async {
    final headers = await getHeaders(auth: true);
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: headers,
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to delete category: ${response.statusCode} - ${response.body}');
    }
  }

  // ============ ADMIN - ORDERS ============
  static Future<List<Map<String, dynamic>>> fetchAdminOrders() async {
    final headers = await getHeaders(auth: true);
    final response = await http.get(
      Uri.parse('$baseUrl/admin/orders'),
      headers: headers,
    );
    
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load orders');
    }
  }

  static Future<void> updateOrderStatus(int orderId, String status) async {
    final headers = await getHeaders(auth: true);
    final response = await http.put(
      Uri.parse('$baseUrl/admin/orders/$orderId/status'),
      headers: headers,
      body: json.encode({'status': status}),
    );
    
    if (response.statusCode != 200) {
      throw Exception('Failed to update order status');
    }
  }

  // ============ IMAGE UPLOAD ============
  static Future<String> uploadImage(List<int> imageBytes, String fileName) async {
    final token = await getToken();
    final uri = Uri.parse('$baseUrl/upload');
    
    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(http.MultipartFile.fromBytes(
      'image',
      imageBytes,
      filename: fileName,
    ));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['url'];
    } else {
      throw Exception('Failed to upload image');
    }
  }
}
