import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class NotificationService {
  static Future<Map<String, dynamic>> fetchNotifications() async {
    final token = await AuthService().getToken();
    if (token == null) return {'notifications': [], 'unread_count': 0};

    final url = ApiConfig.buildUrl('/api/notifications');
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  static Future<void> markAsRead() async {
    final token = await AuthService().getToken();
    if (token == null) return;

    final url = ApiConfig.buildUrl('/api/notifications/mark-read');
    await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }
}
