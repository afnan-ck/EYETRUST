import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class SearchService {
  /// Perform a unified search for users and reviews.
  /// Returns a map with keys `users_results` and `review_results`.
  static Future<Map<String, dynamic>> search(String query) async {
    final token = await AuthService().getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }
    final url =
        '${ApiConfig.baseUrl}/api/search?q=${Uri.encodeComponent(query)}';
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Search failed: ${response.statusCode}');
    }
  }
}
