import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class AffiliateService {
  final AuthService _authService = AuthService();

  Future<bool> joinAffiliateProgram() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await http.post(
      Uri.parse(ApiConfig.buildUrl('/api/affiliate/join')),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      // Refresh user profile to update local state
      await _authService.getUserProfile();
      return true;
    } else {
      throw Exception('Failed to join affiliate program');
    }
  }

  Future<Map<String, dynamic>> getRewardsBalance() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await http.get(
      Uri.parse(ApiConfig.buildUrl('/api/rewards/balance')),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load rewards balance');
    }
  }
}

class PlatformInfo {
  final String displayName;
  final String logoAsset;
  final String id;

  PlatformInfo({
    required this.displayName,
    required this.logoAsset,
    required this.id,
  });
}

class AffiliateLinkConverter {
  static const String _defaultAmazonTag = 'eyetrust-21';

  Future<Map<String, dynamic>> validateAndConvert(
    String url,
    bool isAssociate, [
    Map<String, dynamic>? affiliateIds,
  ]) async {
    try {
      final uri = Uri.parse(url);
      final host = uri.host.toLowerCase();

      if (host.contains('amazon')) {
        return _processAmazon(uri, isAssociate, affiliateIds);
      } else if (host.contains('flipkart')) {
        return _mockProcess(uri, 'Flipkart', 'FK', isAssociate);
      } else if (host.contains('myntra')) {
        return _mockProcess(uri, 'Myntra', 'MY', isAssociate);
      } else if (host.contains('ajio')) {
        return _mockProcess(uri, 'Ajio', 'AJ', isAssociate);
      }

      return {
        'success': false,
        'error':
            'Unsupported platform. We currently support Amazon, Flipkart, Myntra, and Ajio.'
      };
    } catch (e) {
      return {'success': false, 'error': 'Invalid URL format'};
    }
  }

  Map<String, dynamic> _processAmazon(
      Uri uri, bool isAssociate, Map<String, dynamic>? affiliateIds) {
    // Extract ASIN
    // Common patterns: /dp/ASIN, /gp/product/ASIN
    final pathSegments = uri.pathSegments;
    String? asin;

    // Simple heuristic for ASIN (10 alphanumeric)
    for (int i = 0; i < pathSegments.length; i++) {
      if ((pathSegments[i] == 'dp' || pathSegments[i] == 'product') &&
          i + 1 < pathSegments.length) {
        asin = pathSegments[i + 1];
        break;
      }
      // Sometimes ASIN is just there like /.../ASIN/...
      if (RegExp(r'^[A-Z0-9]{10}$').hasMatch(pathSegments[i])) {
        asin = pathSegments[i];
        break;
      }
    }

    if (asin == null) {
      return {
        'success': false,
        'error': 'Could not detect Amazon Product ID (ASIN)'
      };
    }

    // Determine Tag
    String tag = _defaultAmazonTag;
    bool isUserTag = false;

    if (isAssociate &&
        affiliateIds != null &&
        affiliateIds['amazon'] != null &&
        affiliateIds['amazon'].toString().isNotEmpty) {
      tag = affiliateIds['amazon'];
      isUserTag = true;
    }

    // Reconstruct URL
    final newUrl = Uri.https(uri.host, uri.path, {'tag': tag}).toString();

    return {
      'success': true,
      'affiliateLink': newUrl,
      'productId': asin,
      'platformInfo': PlatformInfo(
          displayName: 'Amazon',
          logoAsset:
              '🅰️', // Using emoji as placeholder if asset path not known
          id: 'amazon'),
      'isUserAffiliateLink': isUserTag
    };
  }

  Map<String, dynamic> _mockProcess(
      Uri uri, String name, String code, bool isAssociate) {
    return {
      'success': true,
      'affiliateLink': uri.toString(), // Mock passthrough
      'productId': 'ID-${DateTime.now().millisecondsSinceEpoch}',
      'platformInfo': PlatformInfo(
          displayName: name, logoAsset: code, id: name.toLowerCase()),
      'isUserAffiliateLink': isAssociate
    };
  }
}
