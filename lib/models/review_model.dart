class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoURL;
  final String productId;
  final String productName;
  final String productCategory;
  final String content;
  final double rating;
  final List<String> mediaUrls;
  final List<String> mediaTypes;
  final String? originalProductUrl;
  final String? detectedPlatform;
  final String? productIdExtracted;
  final String? affiliateLink;
  final String? affiliateId;
  final bool isUserAffiliateLink;
  final int helpfulCount;
  final int notHelpfulCount;
  final int clickCount;
  final int conversionCount;
  final int commentCount;
  final double earnings;
  final DateTime createdAt;
  final String? title;
  final double? authorCredibilityScore;
  final bool isSaved;
  final DateTime? savedAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoURL,
    required this.productId,
    required this.productName,
    required this.productCategory,
    required this.content,
    required this.rating,
    this.mediaUrls = const [],
    this.mediaTypes = const [],
    this.originalProductUrl,
    this.detectedPlatform,
    this.productIdExtracted,
    this.affiliateLink,
    this.affiliateId,
    this.isUserAffiliateLink = false,
    this.helpfulCount = 0,
    this.notHelpfulCount = 0,
    this.clickCount = 0,
    this.conversionCount = 0,
    this.commentCount = 0,
    this.earnings = 0.0,
    required this.createdAt,
    this.title,
    this.authorCredibilityScore,
    this.isSaved = false,
    this.savedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'].toString(),
      userId: json['author_id'].toString(),
      userName: json['author_name'] ?? 'Unknown',
      productId: '0', // Not provided by backend yet
      productName: json['product_name'] ?? 'Product',
      productCategory: 'General',
      content: json['text'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          ((json['timestamp'] as num?)?.toInt() ?? 0) * 1000),
      title: json['title'],
      authorCredibilityScore:
          (json['author_credibility_score'] as num?)?.toDouble(),
      helpfulCount: json['helpful_count'] ?? 0,
      notHelpfulCount: json['not_helpful_count'] ?? 0,
      commentCount: json['comment_count'] ?? 0,
      affiliateLink: json['product_link'], // Map product_link to affiliateLink
      affiliateId: json['affiliate_tag'], // Map affiliate_tag to affiliateId
      isUserAffiliateLink: json['link_type'] == 'USER_DIRECT',
      mediaUrls: (json['media_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      mediaTypes: (json['media_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isSaved: json['saved_at'] != null &&
          (json['saved_at'] is bool
              ? json['saved_at']
              : (json['saved_at'] as num) > 0),
      // Handle saved_at being a boolean or timestamp safely
      savedAt: json['saved_at'] != null && json['saved_at'] is num
          ? DateTime.fromMillisecondsSinceEpoch(
              ((json['saved_at'] as num) * 1000).toInt())
          : null,
    );
  }
}
