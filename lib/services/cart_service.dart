
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class CartService {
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

  // ADD TO CART

  Future<void> addToCart(
    int productId, {
    int quantity = 1,
    String selectedSize = 'M',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: headers,
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
        'selected_size': selectedSize,
      }),
    );

    decodeResponse(response);
  }

  // GET CART ITEMS

  Future<List<dynamic>> getCart() async {
    final response = await http.get(
      Uri.parse('$baseUrl/cart'),
      headers: headers,
    );

    return List<dynamic>.from(
      decodeResponse(response),
    );
  }

  // REMOVE FROM CART

  Future<void> removeFromCart(
    int productId, {
    String selectedSize = 'M',
  }) async {
    final uri = Uri.parse('$baseUrl/cart/$productId').replace(
      queryParameters: {
        'selected_size': selectedSize,
      },
    );

    final response = await http.delete(
      uri,
      headers: headers,
    );

    decodeResponse(response);
  }

  // CREATE RAZORPAY PAYMENT ORDER

  Future<Map<String, dynamic>> createPaymentOrder({
    required int addressId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/payments/create-order'),
      headers: headers,
      body: jsonEncode({
        'address_id': addressId,
      }),
    );

    return Map<String, dynamic>.from(
      decodeResponse(response),
    );
  }

  // VERIFY RAZORPAY PAYMENT

  Future<Map<String, dynamic>> verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/payments/verify'),
      headers: headers,
      body: jsonEncode({
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
      }),
    );

    return Map<String, dynamic>.from(
      decodeResponse(response),
    );
  }

  // OLD CHECKOUT - PAYMENT IS NOW REQUIRED

  Future<Map<String, dynamic>> checkout({
    required int addressId,
  }) async {
    throw Exception(
      'Please use Razorpay payment checkout instead.',
    );
  }

  // GET MY ORDERS

  Future<List<dynamic>> getMyOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
    );

    return List<dynamic>.from(
      decodeResponse(response),
    );
  }
}

