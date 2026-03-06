/// URL Helper Utilities for sanitizing and validating product links

/// Sanitizes a product link by trimming whitespace and prepending https://
/// if the link starts with a known domain without a protocol.
String sanitizeProductLink(String? link) {
  if (link == null || link.isEmpty) return '';

  String trimmed = link.trim();

  // If already has a protocol, return as-is
  if (trimmed.toLowerCase().startsWith('http://') ||
      trimmed.toLowerCase().startsWith('https://')) {
    return trimmed;
  }

  // List of known domains that need https:// prepended
  final knownDomains = [
    'amzn.in',
    'amzn.to',
    'amazon.',
    'flipkart.',
    'meesho.',
    'myntra.',
    'bit.ly',
    'goo.gl',
    'tinyurl.com',
  ];

  // Check if the link starts with any known domain
  for (final domain in knownDomains) {
    if (trimmed.startsWith(domain)) {
      return 'https://$trimmed';
    }
  }

  // For unrecognized domains without protocol, still prepend https://
  // to give it a chance to work
  if (!trimmed.contains('://') && trimmed.contains('.')) {
    return 'https://$trimmed';
  }

  return trimmed;
}

/// Checks if a URL is potentially valid for launching
bool isValidProductUrl(String? url) {
  if (url == null || url.isEmpty) return false;

  final sanitized = sanitizeProductLink(url);
  try {
    final uri = Uri.parse(sanitized);
    return uri.hasScheme && uri.host.isNotEmpty;
  } catch (e) {
    return false;
  }
}
