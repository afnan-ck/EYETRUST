import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/review_model.dart';

class AuthService {
  // Store JWT token
  static const String _tokenKey = 'auth_token';

  // Use the new ApiClient singleton
  final ApiClient _apiClient = ApiClient();

  /// Register a new user - Returns OTP data for verification
  /// Returns Map with 'requires_verification', 'phone_number', 'password_hash', 'display_name'
  /// After verification, returns 'token'
  Future<Map<String, dynamic>> register({
    required String phoneNumber,
    required String countryCode,
    required String password,
    required String displayName,
  }) async {
    final url = ApiConfig.buildUrl(ApiConfig.registerEndpoint);
    final body = {
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'password': password,
      'display_name': displayName,
    };

    print('🔵 AUTH REQUEST: POST $url');

    try {
      final response = await _apiClient.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // OTP flow - requires verification
        if (data['requires_verification'] == true) {
          return {
            'requires_verification': true,
            'phone_number': data['phone_number'],
            'country_code': data['country_code'],
            'password_hash': data['password_hash'],
            'display_name': data['display_name'],
          };
        }
        // Legacy flow - direct token
        if (data['token'] != null) {
          await _saveToken(data['token']);
          return {'token': data['token'], 'requires_verification': false};
        }
      } else if (response.statusCode == 201) {
        // Registration complete (after OTP)
        final token = data['token'] as String;
        await _saveToken(token);
        return {
          'token': token,
          'requires_verification': false,
          'user': data['user']
        };
      } else if (response.statusCode == 409) {
        throw Exception(
            data['message'] ?? data['description'] ?? 'User already exists');
      } else if (response.statusCode == 400) {
        throw Exception(
            data['message'] ?? data['description'] ?? 'Invalid data provided');
      } else {
        throw Exception('Registration failed. Please try again.');
      }

      return data;
    } on ApiException {
      // Re-throw ApiException (already user-friendly)
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(
          'Cannot connect to server. Please check your internet connection.');
    }
  }

  /// Login an existing user
  /// Returns the JWT token on success
  /// Throws exception with user-friendly message on error
  Future<String> login({
    required String phoneNumber,
    required String countryCode,
    required String password,
  }) async {
    final url = ApiConfig.buildUrl(ApiConfig.loginEndpoint);
    final body = {
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'password': password,
    };

    // 🔵 DEBUG: Print request details
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 AUTH REQUEST: POST $url');
    print('📱 Platform: ${ApiConfig.platformInfo}');
    print('📤 Headers: {Content-Type: application/json}');
    print('📦 Body: ${jsonEncode({
          'phone_number': phoneNumber,
          'password': '******', // Don't log actual password
        })}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await _apiClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      // 📥 DEBUG: Print response details
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      // Handle different status codes
      if (response.statusCode == 200) {
        // ✅ Success
        final data = jsonDecode(response.body);
        final token = data['token'] as String;

        // Save token to local storage
        await _saveToken(token);

        print('✅ Login successful! Token saved.');
        return token;
      } else if (response.statusCode == 401) {
        // ❌ Invalid credentials
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Invalid phone number or password';
        print('❌ Error 401: $message');
        throw Exception(message);
      } else if (response.statusCode == 400) {
        // ❌ Bad request
        final data = jsonDecode(response.body);
        final message =
            data['message'] ?? data['description'] ?? 'Invalid data provided';
        print('❌ Error 400: $message');
        throw Exception(message);
      } else if (response.statusCode >= 500) {
        // ❌ Server error
        print('❌ Server Error: ${response.statusCode}');
        throw Exception('Server error. Please try again later.');
      } else {
        // ❌ Other errors
        print('❌ Unexpected Error: ${response.statusCode}');
        throw Exception('An unexpected error occurred. Please try again.');
      }
    } on ApiException catch (e) {
      // Re-throw ApiException with user-friendly message
      print('❌ API Error: ${e.message}');
      rethrow;
    } catch (e) {
      if (e is Exception) {
        // Re-throw our custom exceptions
        rethrow;
      } else {
        // Network or other errors
        print('❌ Network Error: $e');
        throw Exception(
            'Cannot connect to server. Please check your internet connection.');
      }
    }
  }

  /// Login with unified identifier (email or phone)
  /// Automatically detects identifier type
  Future<String> loginWithIdentifier({
    required String identifier,
    required String password,
  }) async {
    final url = ApiConfig.buildUrl(ApiConfig.loginEndpoint);
    final body = {
      'identifier': identifier,
      'password': password,
    };

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 LOGIN (Unified): POST $url');
    print('📱 Platform: ${ApiConfig.platformInfo}');
    print(
        '📦 Identifier: ${identifier.contains('@') ? identifier : '(phone)'}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await _apiClient.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'] as String;
        await _saveToken(token);
        print('✅ Login successful! Token saved.');
        return token;
      } else {
        final data = jsonDecode(response.body);
        final message = data['message'] ?? 'Invalid credentials';
        throw Exception(message);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(
          'Cannot connect to server. Please check your connection.');
    }
  }

  /// Register with unified identifier (email or phone)
  Future<Map<String, dynamic>> registerWithIdentifier({
    required String identifier,
    required String password,
    required String displayName,
    String countryCode = '+91',
  }) async {
    final url = ApiConfig.buildUrl(ApiConfig.registerEndpoint);
    final body = {
      'identifier': identifier,
      'password': password,
      'display_name': displayName,
      'country_code': countryCode,
    };

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 REGISTER (Unified): POST $url');
    print('📱 Platform: ${ApiConfig.platformInfo}');
    print(
        '📦 Identifier: ${identifier.contains('@') ? identifier : '(phone)'}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await _apiClient.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // OTP flow required (phone registration)
        if (data['requires_verification'] == true) {
          return {
            'requires_verification': true,
            'phone_number': data['phone_number'],
            'country_code': data['country_code'],
            'password_hash': data['password_hash'],
            'display_name': data['display_name'],
            'dev_otp': data['dev_otp'], // DEV MODE: Pass OTP for display
          };
        }
        return data;
      } else if (response.statusCode == 201) {
        // Email registration - immediate token
        final token = data['token'] as String;
        await _saveToken(token);
        return {
          'token': token,
          'requires_verification': false,
          'email_verified': data['email_verified'] ?? false,
          'user': data['user'],
        };
      } else if (response.statusCode == 409) {
        throw Exception(data['message'] ?? 'User already exists');
      } else {
        throw Exception(data['message'] ?? 'Registration failed');
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(
          'Cannot connect to server. Please check your connection.');
    }
  }

  /// Save token to local storage
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Get stored token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get current user ID from stored token
  Future<int?> getUserId() async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final payload = _decodeJWT(token);
      return payload['user_id'] as int?;
    } catch (e) {
      return null;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Check if user is admin
  Future<bool> get isAdmin async {
    final token = await getToken();
    if (token == null) return false;
    try {
      final payload = _decodeJWT(token);
      return payload['is_admin'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    print('🔓 User logged out. Token removed.');
  }

  /// Fetch reviews from backend
  Future<List<ReviewModel>> getReviews() async {
    final url = ApiConfig.buildUrl(ApiConfig.reviewsEndpoint);

    // 🔵 DEBUG: Print request details
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 GET REVIEWS: $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load reviews: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching reviews: $e');
      throw Exception('Failed to load reviews. Please check your connection.');
    }
  }

  /// Redirect to product page (opens in browser)
  /// Redirect to product page (opens in browser)
  Future<void> redirect(String reviewId) async {
    final url = ApiConfig.buildUrl('/api/reviews/redirect/$reviewId');
    print('🔗 Redirecting to: $url');

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  /// Decode JWT token to get user ID
  Map<String, dynamic> _decodeJWT(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw Exception('Invalid token');
    }

    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    return jsonDecode(decoded);
  }

  /// Get current user profile
  Future<Map<String, dynamic>> getUserProfile() async {
    final token = await getToken();
    if (token == null) {
      throw Exception('No token found');
    }

    final payload = _decodeJWT(token);
    final userId = payload['user_id'];

    final url = ApiConfig.buildUrl('/api/users/$userId');

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 GET USER PROFILE: $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load profile: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching profile: $e');
      throw Exception('Failed to load profile. Please check your connection.');
    }
  }

  /// Update user profile (name, email, photo, password)
  Future<void> updateProfile({
    String? displayName,
    String? email,
    String? photoUrl,
    String? password,
    String? bio,
    String? location,
    Map<String, String>? affiliateIds,
  }) async {
    final token = await getToken();
    if (token == null) {
      throw Exception('No token found');
    }

    final payload = _decodeJWT(token);
    final userId = payload['user_id'];

    final url = ApiConfig.buildUrl('/api/users/$userId');

    final body = <String, dynamic>{};
    if (displayName != null) body['display_name'] = displayName;
    if (email != null) body['email'] = email;
    if (photoUrl != null) body['photo_url'] = photoUrl;
    if (password != null) body['password'] = password;
    if (bio != null) body['bio'] = bio;
    if (location != null) body['location'] = location;
    if (affiliateIds != null) body['affiliate_ids'] = affiliateIds;

    if (body.isEmpty) {
      return; // Nothing to update
    }

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 UPDATE PROFILE: PATCH $url');
    print('📦 Body: ${jsonEncode(body)}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Profile updated successfully');
      } else {
        // Try to decode JSON, fallback to status code message if fails (e.g. HTML response)
        String message;
        try {
          final data = jsonDecode(response.body);
          message = data['message'] ??
              'Failed to update profile (${response.statusCode})';
        } catch (_) {
          // Response was not JSON (e.g. HTML error page)
          message = 'Server error (${response.statusCode}). Please try again.';
          print('⚠️ Non-JSON Error Response: ${response.body}');
        }
        throw Exception(message);
      }
    } catch (e) {
      print('❌ Error updating profile: $e');
      if (e is Exception) {
        rethrow;
      } else {
        throw Exception(
            'Failed to update profile. Please check your connection.');
      }
    }
  }
}
