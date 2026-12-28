
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  static const String baseUrl =
      'https://flutterapp-pmkd.onrender.com';

  Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        return data;
      }

      if (data is Map && data['products'] is List) {
        return data['products'];
      }

      throw Exception('Invalid products response format');
    } else {
      throw Exception(
        'Failed to load products: ${response.statusCode}',
      );
    }
  }
}
