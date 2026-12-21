
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class CartService {
  // Render backend URL
  static const String baseUrl =
      'https://flutterapp-pmkd.onrender.com';

  // Get the logged-in user's access token
  String? get accessToken {
    return Supabase.instance.client.auth.currentSession?.accessToken;
  }

  // Headers for authenticated requests
  Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${accessToken ?? ''}',
    };
  }

  // Add product to cart
  Future<Map<String, dynamic>> addToCart(
    int productId, {
    int quantity = 1,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: headers,
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to add product to cart: ${response.body}',
      );
    }
  }

  // Get cart items
  Future<List<dynamic>> getCart() async {
    final response = await http.get(
      Uri.parse('$baseUrl/cart'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['cart'];
    } else {
      throw Exception('Failed to load cart: ${response.body}');
    }
  }

  // Remove product from cart
  Future<Map<String, dynamic>> removeFromCart(
    int productId,
  ) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/cart/$productId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to remove product: ${response.body}',
      );
    }
  }

  // Checkout and place order
  Future<Map<String, dynamic>> checkout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/checkout'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Checkout failed: ${response.body}');
    }
  }

  // Get previous orders
  Future<List<dynamic>> getMyOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['orders'];
    } else {
      throw Exception('Failed to load orders: ${response.body}');
    }
  }
}
