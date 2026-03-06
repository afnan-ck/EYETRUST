import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class AdminService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> getDashboardStats() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final url = ApiConfig.buildUrl('/api/admin/dashboard');
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard stats: ${response.body}');
    }
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final url = ApiConfig.buildUrl('/api/admin/flagged');
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return List<dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load flagged reviews');
    }
  }

  Future<void> deleteReview(int reviewId) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final url = ApiConfig.buildUrl('/api/admin/reviews/$reviewId');
    final response = await http.delete(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete review');
    }
  }

  Future<Map<String, dynamic>> getUsers(
      {int page = 1, String search = ''}) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    String url = '/api/admin/users?page=$page&limit=20';
    if (search.isNotEmpty) {
      url += '&search=$search';
    }

    final fullUrl = ApiConfig.buildUrl(url);
    final response = await http.get(
      Uri.parse(fullUrl),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<void> deleteUser(int userId) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final url = ApiConfig.buildUrl('/api/admin/users/$userId');
    final response = await http.delete(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to delete user');
    }
  }
}
