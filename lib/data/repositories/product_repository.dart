import 'dart:convert';
import 'package:assignment/data/models/product_model.dart';
import 'package:http/http.dart' as http;

class ProductRepository {
  final String _baseUrl = 'https://api.restful-api.dev';
  final http.Client httpClient;

  ProductRepository({http.Client? httpClient})
    : httpClient = httpClient ?? http.Client();

  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await httpClient.get(Uri.parse('$_baseUrl/objects'));

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((e) => ProductModel.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
