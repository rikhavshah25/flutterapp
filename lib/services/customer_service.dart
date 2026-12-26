
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomerService {
  static const String baseUrl =
      'https://flutterapp-pmkd.onrender.com';

  String get token {
    final session = Supabase.instance.client.auth.currentSession;

    if (session == null) {
      throw Exception('Please login again.');
    }

    return session.accessToken;
  }

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  dynamic decodeResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : null;
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return body;
    }

    final message = body is Map
        ? body['detail']?.toString() ?? 'Request failed'
        : 'Request failed';

    throw Exception(message);
  }

  // ADDRESS SERVICES

  Future<List<dynamic>> getAddresses() async {
    final response = await http.get(
      Uri.parse('$baseUrl/addresses'),
      headers: headers,
    );

    return List<dynamic>.from(decodeResponse(response));
  }

  Future<void> addAddress(Map<String, dynamic> address) async {
    final response = await http.post(
      Uri.parse('$baseUrl/addresses'),
      headers: headers,
      body: jsonEncode(address),
    );

    decodeResponse(response);
  }

  Future<void> updateAddress(
    int addressId,
    Map<String, dynamic> address,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/addresses/$addressId'),
      headers: headers,
      body: jsonEncode(address),
    );

    decodeResponse(response);
  }

  Future<void> deleteAddress(int addressId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/addresses/$addressId'),
      headers: headers,
    );

    decodeResponse(response);
  }

  Future<void> setDefaultAddress(int addressId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/addresses/$addressId/default'),
      headers: headers,
    );

    decodeResponse(response);
  }

  // WISHLIST SERVICES

  Future<List<dynamic>> getWishlist() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wishlist'),
      headers: headers,
    );

    return List<dynamic>.from(decodeResponse(response));
  }

  Future<void> addToWishlist(int productId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wishlist/$productId'),
      headers: headers,
    );

    decodeResponse(response);
  }

  Future<void> removeFromWishlist(int productId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/wishlist/$productId'),
      headers: headers,
    );

    decodeResponse(response);
  }

  // ORDER TRACKING SERVICE

  Future<Map<String, dynamic>> trackOrder(int orderId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/$orderId/tracking'),
      headers: headers,
    );

    return Map<String, dynamic>.from(
      decodeResponse(response),
    );
  }
}
