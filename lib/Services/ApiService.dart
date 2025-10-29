import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/review.dart';

class ApiService {
  // 🔗 Cambia esta URL si el backend cambia
  final String baseUrl = 'https://app-251029003540.azurewebsites.net/api';

  // ================== 🔐 AUTH ==================
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/Auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt', data['token']);
      await prefs.setString('role', data['user']['role']);
      await prefs.setString('userId', data['user']['id'].toString());
      await prefs.setString('email', data['user']['email']);
      await prefs.setString('name', data['user']['name']);

      return data['user'];
    } else {
      throw Exception('Error al iniciar sesión: ${response.body}');
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    final url = Uri.parse('$baseUrl/Auth/register');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al registrar usuario: ${response.body}');
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt');
  }

  // ================== 📦 PRODUCTS ==================
  Future<List<Product>> getProducts() async {
    final url = Uri.parse('$baseUrl/Products');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener productos: ${response.body}');
    }
  }

  Future<void> createProduct(Map<String, dynamic> productData) async {
    final token = await _getToken();
    if (token == null) throw Exception('No se encontró el token');

    final url = Uri.parse('$baseUrl/Products');
    
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(productData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear producto: ${response.body}');
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> productData) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token no encontrado');

    final url = Uri.parse('$baseUrl/Products/$id');
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(productData),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al actualizar producto: ${response.body}');
    }
  }

  Future<void> deleteProduct(String id) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token no encontrado');

    final url = Uri.parse('$baseUrl/Products/$id');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar producto: ${response.body}');
    }
  }

  // ================== ⭐ REVIEWS ==================
  Future<List<Review>> getReviews(String productId) async {
    final url = Uri.parse('$baseUrl/Reviews/product/$productId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Review.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener reviews: ${response.body}');
    }
  }

  Future<void> createReview(Map<String, dynamic> reviewData) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token no encontrado');

    final url = Uri.parse('$baseUrl/Reviews');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(reviewData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear review: ${response.body}');
    }
  }

  // ================== 🛒 ORDERS ==================
  Future<void> createOrder(Map<String, dynamic> orderData) async {
    final token = await _getToken();
    if (token == null) throw Exception('Token no encontrado');

    final url = Uri.parse('$baseUrl/Orders');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(orderData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear pedido: ${response.body}');
    }
  }

  Future<List<dynamic>> getOrders() async {
    final token = await _getToken();
    if (token == null) throw Exception('Token no encontrado');

    final url = Uri.parse('$baseUrl/Orders/user');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener pedidos: ${response.body}');
    }
  }
}

