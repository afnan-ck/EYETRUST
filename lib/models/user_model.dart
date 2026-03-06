class UserModel {
  final String uid;
  final String phoneNumber; // Primary identifier
  final String countryCode;
  final String? email; // Optional for account recovery
  final String displayName;
  final String? photoURL;
  final double credibilityScore;
  final bool isAffiliateAssociate;
  final bool isAdmin;
  final bool phoneVerified;
  final int totalReviews;
  final int helpfulReviews;
  final double totalEarnings;
  final double pendingEarnings;
  final int followers;
  final int following;
  final DateTime createdAt;
  final Map<String, String>? affiliateIds;
  final String? affiliateTag;
  final String? bio;
  final String? location;

  UserModel({
    required this.uid,
    required this.phoneNumber,
    this.countryCode = '+91',
    this.email,
    required this.displayName,
    this.photoURL,
    this.credibilityScore = 0.0,
    this.isAffiliateAssociate = false,
    this.isAdmin = false,
    this.phoneVerified = false,
    this.totalReviews = 0,
    this.helpfulReviews = 0,
    this.totalEarnings = 0.0,
    this.pendingEarnings = 0.0,
    this.followers = 0,
    this.following = 0,
    required this.createdAt,
    this.affiliateIds,
    this.affiliateTag,
    this.bio,
    this.location,
  });

  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? countryCode,
    String? email,
    String? displayName,
    String? photoURL,
    double? credibilityScore,
    bool? isAffiliateAssociate,
    bool? isAdmin,
    bool? phoneVerified,
    int? totalReviews,
    int? helpfulReviews,
    double? totalEarnings,
    double? pendingEarnings,
    int? followers,
    int? following,
    DateTime? createdAt,
    Map<String, String>? affiliateIds,
    String? affiliateTag,
    String? bio,
    String? location,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      credibilityScore: credibilityScore ?? this.credibilityScore,
      isAffiliateAssociate: isAffiliateAssociate ?? this.isAffiliateAssociate,
      isAdmin: isAdmin ?? this.isAdmin,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      totalReviews: totalReviews ?? this.totalReviews,
      helpfulReviews: helpfulReviews ?? this.helpfulReviews,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      pendingEarnings: pendingEarnings ?? this.pendingEarnings,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      createdAt: createdAt ?? this.createdAt,
      affiliateIds: affiliateIds ?? this.affiliateIds,
      affiliateTag: affiliateTag ?? this.affiliateTag,
      bio: bio ?? this.bio,
      location: location ?? this.location,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['id'].toString(),
      phoneNumber: json['phone_number'] ?? '',
      countryCode: json['country_code'] ?? '+91',
      email: json['email'],
      displayName: json['display_name'] ?? 'User',
      photoURL: json['photo_url'],
      credibilityScore: (json['credibility_score'] as num?)?.toDouble() ?? 0.0,
      isAffiliateAssociate: json['is_affiliate_associate'] == true ||
          json['is_affiliate_associate'] == 1,
      isAdmin: json['is_admin'] == true || json['is_admin'] == 1,
      phoneVerified:
          json['phone_verified'] == true || json['phone_verified'] == 1,
      bio: json['bio'],
      location: json['location'],
      createdAt: DateTime.now(),
      affiliateIds: json['affiliate_ids'] != null
          ? Map<String, String>.from(json['affiliate_ids'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': uid,
      'phone_number': phoneNumber,
      'country_code': countryCode,
      'email': email,
      'display_name': displayName,
      'photo_url': photoURL,
      'credibility_score': credibilityScore,
      'is_affiliate_associate': isAffiliateAssociate,
      'is_admin': isAdmin,
      'phone_verified': phoneVerified,
      'bio': bio,
      'location': location,
      'affiliate_ids': affiliateIds,
    };
  }
}
