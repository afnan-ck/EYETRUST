import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/review_model.dart';
import '../models/comment_model.dart';
import 'auth_service.dart';

class ReviewService {
  /// Submit a new review
  static Future<http.Response> submitReview(Map<String, dynamic> payload,
      {List<dynamic>? mediaFiles}) async {
    final url = ApiConfig.buildUrl(ApiConfig.reviewsEndpoint);

    // TODO: Remove debug logging before production
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 SUBMIT REVIEW: POST $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      try {
        var request = http.MultipartRequest('POST', Uri.parse(url));
        request.headers.addAll({
          'Authorization': 'Bearer ${await AuthService().getToken()}'
        }); // Ensure basic auth if not in payload logic (usually AuthService handles it but here we manually add or need to ensure payload has user_id but header is crucial for jwt)
        // Actually app.py verify_jwt looks at Header.
        final token = await AuthService().getToken();
        if (token != null) request.headers['Authorization'] = 'Bearer $token';

        // Add fields
        payload.forEach((key, value) {
          if (value != null) {
            request.fields[key] = value.toString();
          }
        });

        // Add files
        if (mediaFiles != null) {
          for (var file in mediaFiles) {
            if (kIsWeb) {
              final bytes = await file.readAsBytes();
              request.files.add(http.MultipartFile.fromBytes(
                'files',
                bytes,
                filename: file.name,
              ));
            } else if (file.path != null) {
              request.files
                  .add(await http.MultipartFile.fromPath('files', file.path));
            }
          }
        }

        print('🔵 Sending Multipart Request...');
        final streamedResponse = await request.send();
        return await http.Response.fromStream(streamedResponse);
      } catch (e) {
        print('❌ Error submitting review: $e');
        throw Exception('Failed to submit review: $e');
      }
    } catch (e) {
      print('❌ Error submitting review: $e');
      throw Exception('Failed to submit review: $e');
    }
  }

  /// Fetch reviews from backend
  static Future<List<ReviewModel>> fetchReviews() async {
    final url = ApiConfig.buildUrl(ApiConfig.reviewsEndpoint);

    // TODO: Remove debug logging before production
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 FETCH REVIEWS: GET $url');
    print('📱 Platform: ${ApiConfig.platformInfo}');
    print('🌐 Base URL: ${ApiConfig.baseUrl}');
    print('📍 Endpoint: ${ApiConfig.reviewsEndpoint}');
    print('🔗 Full URL: $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.get(Uri.parse(url));

      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body Length: ${response.body.length} bytes');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('✅ Successfully parsed ${data.length} reviews');
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      } else {
        print('❌ Failed with status code: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
        throw Exception('Failed to load reviews: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching reviews: $e');
      print('❌ Error type: ${e.runtimeType}');

      // Provide more specific error messages
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception(
            'Cannot connect to server. Please check if the backend is running on ${ApiConfig.baseUrl}');
      } else if (e.toString().contains('XMLHttpRequest')) {
        throw Exception(
            'CORS error. Please ensure the backend has CORS enabled.');
      } else {
        throw Exception('Failed to load reviews: ${e.toString()}');
      }
    }
  }

  /// Fetch reviews for a specific user
  static Future<List<ReviewModel>> fetchUserReviews(int userId) async {
    final url = ApiConfig.buildUrl('/api/users/$userId/reviews');

    // TODO: Remove debug logging before production
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 FETCH USER REVIEWS: GET $url');
    print('🆔 User ID: $userId');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.get(Uri.parse(url));

      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body Length: ${response.body.length} bytes');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('✅ Successfully parsed ${data.length} user reviews');
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      } else {
        print('❌ Failed with status code: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
        throw Exception('Failed to load user reviews: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching user reviews: $e');
      print('❌ Error type: ${e.runtimeType}');
      throw Exception('Failed to load user reviews: ${e.toString()}');
    }
  }

  /// Submit a vote for a review (HELPFUL or NOT_HELPFUL)
  static Future<Map<String, dynamic>> submitVote(
      String reviewId, String voteType) async {
    final authService = AuthService();
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = ApiConfig.buildUrl('/api/reviews/$reviewId/vote');

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 SUBMIT VOTE: $voteType for review $reviewId');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'vote_type': voteType}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to submit vote: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error submitting vote: $e');
      throw Exception('Failed to submit vote');
    }
  }

  /// Toggle save status for a review
  static Future<Map<String, dynamic>> saveReview(String reviewId) async {
    final authService = AuthService();
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = ApiConfig.buildUrl('/api/reviews/$reviewId/save');

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 SAVE REVIEW: POST $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to save review: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error saving review: $e');
      throw Exception('Failed to save review');
    }
  }

  /// Fetch saved reviews
  static Future<List<ReviewModel>> getSavedReviews() async {
    final authService = AuthService();
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = ApiConfig.buildUrl('/api/reviews/saved');

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 GET SAVED REVIEWS: GET $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load saved reviews: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching saved reviews: $e');
      throw Exception('Failed to load saved reviews');
    }
  }

  /// Submit a comment for a review
  static Future<http.Response> submitComment({
    required String reviewId,
    required String userId,
    required String commentText,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    if (token == null) {
      throw Exception('User not logged in');
    }
    final url = ApiConfig.buildUrl('/api/reviews/$reviewId/comment');
    final payload = {
      'user_id': userId,
      'text': commentText,
    };
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 SUBMIT COMMENT: POST $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );
      return response;
    } catch (e) {
      print('❌ Error submitting comment: $e');
      throw Exception('Failed to submit comment: $e');
    }
  }

  /// Fetch comments for a review
  static Future<List<CommentModel>> fetchComments(String reviewId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    // Allow public access to comments

    final url = ApiConfig.buildUrl('/api/reviews/$reviewId/comments');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 FETCH COMMENTS: GET $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    try {
      final headers = <String, String>{};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => CommentModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load comments: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching comments: $e');
      throw Exception('Failed to fetch comments: $e');
    }
  }

  /// Edit an existing comment
  static Future<http.Response> editComment({
    required String commentId,
    required String newText,
  }) async {
    final authService = AuthService();
    final token = await authService.getToken();
    if (token == null) {
      throw Exception('User not logged in');
    }
    final url = ApiConfig.buildUrl('/api/comments/$commentId');
    final payload = {'text': newText};

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 EDIT COMMENT: PATCH $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );
      return response;
    } catch (e) {
      print('❌ Error editing comment: $e');
      throw Exception('Failed to edit comment: $e');
    }
  }

  static Future<http.Response> deleteComment(String commentId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final url = ApiConfig.buildUrl('/api/comments/$commentId');
    return http.delete(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> deleteReview(String reviewId) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final url = ApiConfig.buildUrl('/api/reviews/$reviewId');
    return http.delete(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> editReview(
      String reviewId, Map<String, dynamic> payload,
      {List<dynamic>? mediaFiles, List<String>? removeMediaUrls}) async {
    final authService = AuthService();
    final token = await authService.getToken();
    final url = ApiConfig.buildUrl('/api/reviews/$reviewId');

    try {
      var request = http.MultipartRequest('PATCH', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // Add fields
      payload.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // Add removal list
      if (removeMediaUrls != null && removeMediaUrls.isNotEmpty) {
        request.fields['remove_media_urls'] = jsonEncode(removeMediaUrls);
      }

      // Add new files
      if (mediaFiles != null) {
        for (var file in mediaFiles) {
          if (kIsWeb) {
            final bytes = await file.readAsBytes();
            request.files.add(http.MultipartFile.fromBytes(
              'files',
              bytes,
              filename: file.name,
            ));
          } else if (file.path != null) {
            request.files
                .add(await http.MultipartFile.fromPath('files', file.path));
          }
        }
      }

      final streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    } catch (e) {
      print('❌ Error editing review: $e');
      throw Exception('Failed to edit review: $e');
    }
  }

  /// Update product link for a review
  static Future<void> updateReviewLink(String reviewId, String newLink) async {
    final authService = AuthService();
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('User not logged in');
    }

    final url = ApiConfig.buildUrl('/api/reviews/$reviewId');

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔵 UPDATE REVIEW LINK: PATCH $url');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    final response = await http.patch(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'product_link': newLink}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update link: ${response.statusCode}');
    }
  }

  static Future<void> recordClick({
    required String reviewId,
    required bool isUserAffiliateLink,
    required String linkType,
  }) async {
    final url = ApiConfig.buildUrl('/api/reviews/$reviewId/click');
    try {
      await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'is_user_affiliate': isUserAffiliateLink,
          'link_type': linkType,
        }),
      );
    } catch (e) {
      // Fail silently - click tracking should not block UX
      print('Failed to record click: $e');
    }
  }
}
