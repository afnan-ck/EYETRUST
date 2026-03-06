class PlatformInfo {
  final String name;
  final String displayName;
  final String logoAsset;
  final String color;

  PlatformInfo({
    required this.name,
    required this.displayName,
    required this.logoAsset,
    required this.color,
  });
}

class LinkParserService {
  // Supported platforms configuration
  static final Map<String, PlatformInfo> _platforms = {
    'amazon': PlatformInfo(
      name: 'amazon',
      displayName: 'Amazon',
      logoAsset: '🛒',
      color: '#FF9900',
    ),
    'flipkart': PlatformInfo(
      name: 'flipkart',
      displayName: 'Flipkart',
      logoAsset: '🛍️',
      color: '#2874F0',
    ),
    'myntra': PlatformInfo(
      name: 'myntra',
      displayName: 'Myntra',
      logoAsset: '👗',
      color: '#FF3F6C',
    ),
    'ajio': PlatformInfo(
      name: 'ajio',
      displayName: 'Ajio',
      logoAsset: '👔',
      color: '#C1282D',
    ),
  };

  /// Detect platform from URL
  String? detectPlatform(String url) {
    final lowerUrl = url.toLowerCase();

    if (lowerUrl.contains('amazon.in') || lowerUrl.contains('amazon.com')) {
      return 'amazon';
    } else if (lowerUrl.contains('flipkart.com')) {
      return 'flipkart';
    } else if (lowerUrl.contains('myntra.com')) {
      return 'myntra';
    } else if (lowerUrl.contains('ajio.com')) {
      return 'ajio';
    }

    return null;
  }

  /// Extract product ID based on platform
  String? extractProductId(String url, String platform) {
    try {
      switch (platform) {
        case 'amazon':
          return _extractAmazonProductId(url);
        case 'flipkart':
          return _extractFlipkartProductId(url);
        case 'myntra':
          return _extractMyntraProductId(url);
        case 'ajio':
          return _extractAjioProductId(url);
        default:
          return null;
      }
    } catch (e) {
      print('Error extracting product ID: $e');
      return null;
    }
  }

  /// Amazon ASIN extraction (e.g., /dp/B08L5TNJHG or /gp/product/B08L5TNJHG)
  String? _extractAmazonProductId(String url) {
    // Pattern: /dp/{ASIN} or /gp/product/{ASIN}
    final dpPattern = RegExp(r'/dp/([A-Z0-9]{10})');
    final gpPattern = RegExp(r'/gp/product/([A-Z0-9]{10})');

    var match = dpPattern.firstMatch(url);
    if (match != null) {
      return match.group(1);
    }

    match = gpPattern.firstMatch(url);
    if (match != null) {
      return match.group(1);
    }

    return null;
  }

  /// Flipkart product ID extraction (e.g., /p/itm...)
  String? _extractFlipkartProductId(String url) {
    // Pattern: /p/{PID}
    final pattern = RegExp(r'/p/(itm[a-z0-9]+)', caseSensitive: false);
    final match = pattern.firstMatch(url);
    return match?.group(1);
  }

  /// Myntra product ID extraction (numeric ID in URL)
  String? _extractMyntraProductId(String url) {
    // Pattern: myntra.com/{product-name}/{PRODUCT_ID}
    final pattern = RegExp(r'/(\d{7,10})(?:/|$)');
    final match = pattern.firstMatch(url);
    return match?.group(1);
  }

  /// Ajio product ID extraction
  String? _extractAjioProductId(String url) {
    // Pattern: /p/{PID}
    final pattern = RegExp(r'/p/(\d+)', caseSensitive: false);
    final match = pattern.firstMatch(url);
    return match?.group(1);
  }

  /// Validate if URL is a supported product URL
  bool isValidProductUrl(String url) {
    final platform = detectPlatform(url);
    if (platform == null) return false;

    final productId = extractProductId(url, platform);
    return productId != null;
  }

  /// Get platform information
  PlatformInfo? getPlatformInfo(String platform) {
    return _platforms[platform];
  }

  /// Get all supported platforms
  List<PlatformInfo> getAllPlatforms() {
    return _platforms.values.toList();
  }
}
