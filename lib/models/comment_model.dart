class CommentModel {
  final int id;
  final int userId;
  final String text;
  final DateTime createdAt;
  final String authorName;
  final String? authorPhotoUrl;
  final double authorCredibilityScore;

  CommentModel({
    required this.id,
    required this.userId,
    required this.text,
    required this.createdAt,
    this.authorName = 'Unknown',
    this.authorPhotoUrl,
    this.authorCredibilityScore = 0.0,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      text: json['text'] as String,
      // Handle timestamp (seconds) -> DateTime
      createdAt: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              ((json['timestamp'] as num).toDouble() * 1000).round())
          : DateTime.now(),
      authorName: json['author_name'] as String? ?? 'Unknown',
      authorPhotoUrl: json['author_photo_url'] as String?,
      authorCredibilityScore:
          (json['author_credibility_score'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'text': text,
      'timestamp': createdAt.millisecondsSinceEpoch / 1000,
      'author_name': authorName,
      'author_photo_url': authorPhotoUrl,
      'author_credibility_score': authorCredibilityScore,
    };
  }
}
